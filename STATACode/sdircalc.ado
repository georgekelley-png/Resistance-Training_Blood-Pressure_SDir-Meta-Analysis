
*! sdircalc.ado (Developed by Dr. George A. Kelley)
*! Version 1.0.0
*! Stata version 16.0
*! Calculates standardized difference of individual response (SDir) and related statistics row by row.

program define sdircalc
    version 16.0

    syntax varlist(min=4 max=4 numeric) [if] [in], GENerate(name)

    // Identify input variables
    tokenize `varlist'

    local n_int    `1'
    local d_sd_int `2'
    local n_con    `3'
    local d_sd_con `4'

    // Restrict calculations to selected observations
    marksample touse

    // Define output variable names
    local diff     `generate'_diff
    local sd       `generate'_sd
    local variance `generate'_var
    local se       `generate'_se

    // Check output variable names
    foreach v in `diff' `sd' `variance' `se' {
        capture confirm new variable `v'
        if _rc {
            display as error "Variable `v' already exists or has an invalid name."
            exit 110
        }
    }

    // 1. Difference between intervention and control SD
    generate double `diff' = ///
        `d_sd_int' - `d_sd_con' if `touse'

    label variable `diff' "Difference in standard deviations"

    // 2. Signed square root of the difference in squared SDs
    generate double `sd' = ///
        cond(`diff' > 0, ///
        sqrt(`d_sd_int'^2 - `d_sd_con'^2), ///
        -sqrt(abs(`d_sd_int'^2 - `d_sd_con'^2))) if `touse'

    label variable `sd' "Signed square root of SD difference"

    // 3. Signed squared value of the previous result
    generate double `variance' = ///
        cond(`sd' > 0, `sd'^2, -`sd'^2) if `touse'

    label variable `variance' "Signed variance"

    // 4. Standard error calculation
    generate double `se' = ///
        sqrt(2 * ( ///
        `d_sd_int'^4 / (`n_int' - 1) + ///
        `d_sd_con'^4 / (`n_con' - 1) ///
        )) if `touse'

    label variable `se' "Standard error"

    // Display generated variables
    display as result "sdircalc completed successfully."
    display as result "Generated variables:"
    display as result "  `diff'"
    display as result "  `sd'"
    display as result "  `variance'"
    display as result "  `se'"

end
