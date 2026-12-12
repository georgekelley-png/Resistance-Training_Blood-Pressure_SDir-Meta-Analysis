*! version 2.0.1  07dec2026
*! Post-estimation Prediction Interval after -metan- (RE, IVhet, & FTT Proportions) - Created by Dr. George A. Kelley
program define metan_pi, rclass
    version 16.0

    syntax [, Level(cilevel) SQRT FTT PROPOrtion HMean(numlist max=1 >0) ///
              IVHet REPlace SAVing(string) EXPort(string)]

    // 1. Validate r() scalars from metan
    if ("`r(k)'" == "" | "`r(eff)'" == "" | "`r(se_eff)'" == "" | "`r(tau2)'" == "") {
        di as error "Required scalars r(k), r(eff), r(se_eff), and r(tau2) not found."
        di as error "Run -metan- with a random-effects or IVhet model before calling -metan_pi-."
        exit 198
    }

    tempname k eff se_eff tau2 df tcrit se_pi lb ub
    tempname eff_t lb_t ub_t neff_est neff_pi

    scalar `k'      = r(k)
    scalar `eff'    = r(eff)
    scalar `se_eff' = r(se_eff)
    scalar `tau2'   = r(tau2)

    if (`k' < 3) {
        di as error "At least 3 studies (k >= 3) are required for df = k - 2 > 0."
        exit 2001
    }

    if (`tau2' == .) {
        di as error "r(tau2) is missing. Ensure -metan- estimated between-study variance (RE or IVhet)."
        exit 198
    }

    // Auto-detect IVhet and FTT from metan's returned macros if not explicitly typed
    local is_ivhet = ("`ivhet'" != "" | lower("`r(model)'") == "ivhet" | lower("`r(method)'") == "ivhet")
    local is_ftt   = ("`ftt'" != "" | "`proportion'" != "" | lower("`r(transform)'") == "ftt")

    if ("`sqrt'" != "" & `is_ftt') {
        di as error "Options -sqrt- and -ftt-/-proportion- cannot be combined."
        exit 198
    }

    if ("`replace'" != "" & "`sqrt'" == "" & !`is_ftt') {
        di as error "Option -replace- requires -sqrt-, -ftt-, or -proportion-."
        exit 198
    }

    // 2. Calculate Base (Untransformed / FTT-scale) Prediction Interval
    scalar `df'    = `k' - 2
    scalar `tcrit' = invttail(`df', (100 - `level') / 200)
    scalar `se_pi' = sqrt(`se_eff'^2 + `tau2')
    scalar `lb'    = `eff' - `tcrit' * `se_pi'
    scalar `ub'    = `eff' + `tcrit' * `se_pi'

    // 3. Calculate Transformations (Signed Sqrt or Inverse Freeman-Tukey Proportion)
    if ("`sqrt'" != "") {
        local t_label "Signed Sqrt"
        scalar `eff_t' = sign(`eff') * sqrt(abs(`eff'))
        scalar `lb_t'  = sign(`lb')  * sqrt(abs(`lb'))
        scalar `ub_t'  = sign(`ub')  * sqrt(abs(`ub'))
    }
    else if (`is_ftt') {
        local t_label "Proportion (Inv-FTT)"
        if ("`hmean'" != "") {
            scalar `neff_est' = `hmean'
            scalar `neff_pi'  = `hmean'
        }
        else {
            // Doi & Xu (2021) inverse-variance effective sample size (N_eff = 1/V)
            scalar `neff_est' = 1 / (`se_eff'^2)
            scalar `neff_pi'  = 1 / (`se_pi'^2)
        }

        _metan_pi_invftt `eff' `neff_est' 0
        scalar `eff_t' = r(prop)

        _metan_pi_invftt `lb' `neff_pi' 1
        scalar `lb_t' = r(prop)

        _metan_pi_invftt `ub' `neff_pi' 2
        scalar `ub_t' = r(prop)
    }

    // 4. Display Results Table
    local mod_label  = cond(`is_ivhet', "Doi IVhet", "Random-Effects")
    local base_label = cond(`is_ftt', "FTT Scale (Radians)", "Untransformed")

    di as text _n "Prediction Interval after {bf:metan} [`mod_label'] (t-dist, df = " as result `df' as text ")"
    di as text "{hline 66}"
    di as text %22s "Scale" " {c |} " %12s "Estimate" "   " %25s "[`level'% Prediction Interval]"
    di as text "{hline 23}{c +}{hline 42}"

    if ("`replace'" == "") {
        di as text %22s "`base_label'" " {c |} " ///
           as result %12.4f `eff' "   " %11.4f `lb' "   " %11.4f `ub'
    }

    if ("`sqrt'" != "" | `is_ftt') {
        local disp_t_label = cond("`replace'" != "", "`t_label' (Replaced)", "`t_label'")
        di as text %22s "`disp_t_label'" " {c |} " ///
           as result %12.4f `eff_t' "   " %11.4f `lb_t' "   " %11.4f `ub_t'
    }
    di as text "{hline 66}"
    di as text "Studies (k) = " as result `k' ///
       as text " | tau^2 = " as result %8.4f `tau2' ///
       as text " | SE(PI) = " as result %8.4f `se_pi'

    if (`is_ftt') {
        if ("`hmean'" != "") {
            di as text "FTT Back-transform: Miller harmonic mean (N_h = " as result %8.2f `hmean' as text ")"
        }
        else {
            di as text "FTT Back-transform: Doi-Xu inverse variance (N_eff_PI = " as result %8.2f `neff_pi' as text ")"
        }
    }

    // 5. Export to Dataset (.dta) if saving() specified
    if (`"`saving'"' != "") {
        _metan_pi_parse `saving'
        local sav_file `"`s(filename)'"'
        local sav_rep  `"`s(replace)'"'

        preserve
        clear
        if (("`sqrt'" != "" | `is_ftt') & "`replace'" == "") {
            quietly set obs 2
            gen str22 scale = "`base_label'" in 1
            replace scale   = "`t_label'"    in 2
            gen str14 model = "`mod_label'"
            gen double k      = `k'
            gen double df     = `df'
            gen double tau2   = `tau2'
            gen double se_pi  = `se_pi'
            gen double eff    = `eff'   in 1
            replace eff       = `eff_t' in 2
            gen double pi_lb  = `lb'    in 1
            replace pi_lb     = `lb_t'  in 2
            gen double pi_ub  = `ub'    in 1
            replace pi_ub     = `ub_t'  in 2
        }
        else {
            quietly set obs 1
            gen str22 scale  = cond("`replace'" != "", "`t_label'", "`base_label'")
            gen str14 model  = "`mod_label'"
            gen double k     = `k'
            gen double df    = `df'
            gen double tau2  = `tau2'
            gen double se_pi = `se_pi'
            gen double eff   = cond("`replace'" != "", `eff_t', `eff')
            gen double pi_lb = cond("`replace'" != "", `lb_t',  `lb')
            gen double pi_ub = cond("`replace'" != "", `ub_t',  `ub')
        }
        label var scale "Result scale"
        label var model "Meta-analysis framework"
        label var k     "Number of studies"
        label var df    "Degrees of freedom (k - 2)"
        label var tau2  "Between-study variance (tau-squared)"
        label var se_pi "Prediction interval standard error"
        label var eff   "Pooled effect estimate"
        label var pi_lb "Lower bound of `level'% prediction interval"
        label var pi_ub "Upper bound of `level'% prediction interval"

        save `"`sav_file'"', `sav_rep'
        restore
    }

    // 6. Export to Table (.xlsx, .csv, .txt) if export() specified
    if (`"`export'"' != "") {
        _metan_pi_parse `export'
        local exp_file `"`s(filename)'"'
        local exp_rep  `"`s(replace)'"'

        preserve
        clear
        if (("`sqrt'" != "" | `is_ftt') & "`replace'" == "") {
            quietly set obs 2
            gen str22 Scale    = "`base_label'" in 1
            replace Scale      = "`t_label'"    in 2
            gen str14 Model    = "`mod_label'"
            gen double Studies = `k'
            gen double df      = `df'
            gen double Tau2    = `tau2'
            gen double SE_PI   = `se_pi'
            gen double Estimate = `eff'   in 1
            replace Estimate    = `eff_t' in 2
            gen double PI_Lower = `lb'    in 1
            replace PI_Lower    = `lb_t'  in 2
            gen double PI_Upper = `ub'    in 1
            replace PI_Upper    = `ub_t'  in 2
        }
        else {
            quietly set obs 1
            gen str22 Scale     = cond("`replace'" != "", "`t_label'", "`base_label'")
            gen str14 Model     = "`mod_label'"
            gen double Studies  = `k'
            gen double df       = `df'
            gen double Tau2     = `tau2'
            gen double SE_PI    = `se_pi'
            gen double Estimate = cond("`replace'" != "", `eff_t', `eff')
            gen double PI_Lower = cond("`replace'" != "", `lb_t',  `lb')
            gen double PI_Upper = cond("`replace'" != "", `ub_t',  `ub')
        }

        if (regexm(lower(`"`exp_file'"'), "\.xlsx?$")) {
            export excel using `"`exp_file'"', firstrow(variables) `exp_rep'
        }
        else {
            export delimited using `"`exp_file'"', `exp_rep'
        }
        restore
    }

    // 7. Return r() Results
    return scalar k      = `k'
    return scalar df     = `df'
    return scalar tau2   = `tau2'
    return scalar se_pi  = `se_pi'
    return scalar level  = `level'
    return local  model  "`mod_label'"

    if ("`replace'" != "") {
        return scalar eff   = `eff_t'
        return scalar pi_lb = `lb_t'
        return scalar pi_ub = `ub_t'
    }
    else {
        return scalar eff   = `eff'
        return scalar pi_lb = `lb'
        return scalar pi_ub = `ub'
        if ("`sqrt'" != "") {
            return scalar eff_sqrt   = `eff_t'
            return scalar pi_lb_sqrt = `lb_t'
            return scalar pi_ub_sqrt = `ub_t'
        }
        if (`is_ftt') {
            return scalar eff_prop   = `eff_t'
            return scalar pi_lb_prop = `lb_t'
            return scalar pi_ub_prop = `ub_t'
        }
    }
end

// Helper subroutine: Inverse Freeman-Tukey Double Arcsine Transformation
program define _metan_pi_invftt, rclass
    args t n_eff bound_type
    tempname p_simp v inner p_res

    if (`t' <= 0) {
        return scalar prop = 0
        exit
    }
    if (`t' >= c(pi)) {
        return scalar prop = 1
        exit
    }

    scalar `p_simp' = (sin(`t' / 2))^2
    scalar `v'      = 1 / `n_eff'

    // Doi & Xu (2021) boundary stability check
    if ((`p_simp' / `v') < 2) {
        if (`bound_type' == 1) {
            return scalar prop = 0
        }
        else {
            return scalar prop = `p_simp'
        }
        exit
    }
    if (((1 - `p_simp') / `v') < 2) {
        if (`bound_type' == 2) {
            return scalar prop = 1
        }
        else {
            return scalar prop = `p_simp'
        }
        exit
    }

    // Miller (1978) / Doi-Xu exact inverse formula
    scalar `inner' = sin(`t') + (sin(`t') - (1 / sin(`t'))) / `n_eff'

end
