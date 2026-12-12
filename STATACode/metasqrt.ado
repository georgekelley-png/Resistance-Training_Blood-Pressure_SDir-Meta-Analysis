*! version 1.0.0  30nov2026 (Developed by Dr. George A. Kelley)
*! Post-estimation signed square root transformation for metan scalars

program define metasqrt, rclass
    version 16.0

    syntax [, ADDscalars(namelist) ///
              SAVing(string) ///
              TABle(string) ///
              FORmat(string) ///
              NOHeader ]

    // 1. Verify that metan results exist in r()
    if "`r(ES)'" == "" & "`r(eff)'" == "" {
        display as error "No metan r() scalars found in memory."
        display as error "Please run {cmd:metan} immediately before calling {cmd:metasqrt}."
        exit 198
    }

    // 2. Set default display format
    if "`format'" == "" {
        local format "%9.4f"
    }

    // 3. Build list of target scalars (default + user-specified)
    local default_list "ES ci_low ci_upp tau2"
    local target_list "`default_list' `addscalars'"
    local target_list : list uniq target_list

    // 4. Display header
    if "`noheader'" == "" {
        display as text _n "{hline 56}"
        display as result "Signed Square Root Transformation of {cmd:metan} Scalars"
        display as text "{hline 56}"
        display as text %15s "Scalar" " | " %16s "Original" " | " %16s "Transformed"
        display as text "{hline 16}+{hline 18}+{hline 18}"
    }

    // 5. Prepare temporary postfile to store results for export
    tempname memhold
    tempfile results_dta
    postfile `memhold' str32 scalar double(original transformed) using `results_dta', replace

    // 6. Loop through scalars, apply signed sqrt, and return to r()
    local valid_count = 0
    foreach s of local target_list {
        capture scalar define orig_val = r(`s')
        
        if _rc == 0 & !missing(orig_val) {
            local ++valid_count
            
            // Signed square root: sign(x) * sqrt(|x|)
            if orig_val < 0 {
                scalar define trans_val = -sqrt(abs(orig_val))
            }
            else {
                scalar define trans_val = sqrt(orig_val)
            }

            // Print row to Results window
            display as text %15s "r(`s')" " | " ///
                    as result `format' orig_val " | " ///
                    as result `format' trans_val

            // Save to postfile
            post `memhold' ("`s'") (orig_val) (trans_val)

            // Store in local macros to return at the end
            local out_names "`out_names' `s'"
            scalar define `s'_orig_tmp = orig_val
            scalar define `s'_trans_tmp = trans_val
        }
        else {
            // Warn only if user explicitly requested the scalar via addscalars()
            local is_user : list s in addscalars
            if `is_user' {
                display as text %15s "r(`s')" " | " as error "Not found or missing in r()"
            }
        }
    }

    postclose `memhold'

    if "`noheader'" == "" {
        display as text "{hline 56}"
    }

    if `valid_count' == 0 {
        display as error "None of the specified scalars were found in r()."
        exit 111
    }

    // 7. Export to Stata dataset if saving() is specified
    if `"`saving'"' != "" {
        preserve
        use `results_dta', clear
        label variable scalar "metan r() scalar name"
        label variable original "Original metan scalar value"
        label variable transformed "Signed square root value"
        save `saving'
        restore
    }

    // 8. Export to table (Excel or CSV) if table() is specified
    if `"`table'"' != "" {
        preserve
        use `results_dta', clear
        
        // Parse suboptions (e.g., replace)
        gettoken fname topts : table, parse(",")
        local fname = strtrim(`"`fname'"')
        local topts = subinstr(`"`topts'"', ",", "", 1)
        
        if regexm(lower(`"`fname'"'), "\.csv$") {
            export delimited using `"`fname'"', `topts'
        }
        else {
            export excel using `"`fname'"', firstrow(variables) `topts'
        }
        restore
    }

    // 9. Return transformed scalars in r()
    foreach s of local out_names {
        return scalar `s'_sqrt = `s'_trans_tmp
        return scalar `s'_orig = `s'_orig_tmp
        scalar drop `s'_trans_tmp `s'_orig_tmp
    }
    capture scalar drop orig_val trans_val
end
