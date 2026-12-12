
*! version 1.8.0  05Dec2026 -Developed by Dr. George A. Kelley
*! Proportion of responders per Swinton et al. (2018)
*! Compatible with Stata 16.0 and later

program define propresp
    version 16.0

    // Syntax:
    // var1 = Treatment Effect (TE)
    // var2 = SD of Individual Response (SDir)

    syntax varlist(numeric min=2 max=2) [if] [in], ///
        MCID(real) GENerate(name) [DIRection(string) REPLACE]

    // Check whether output variable already exists
    if "`replace'" == "" {
        confirm new variable `generate'
    }
    else {
        capture drop `generate'
    }

    // Identify input variables
    tokenize `varlist'
    local te `1'
    local sdir `2'

    // Determine tail direction
    // Default:
    // MCID < 0: lower tail
    // MCID >= 0: upper tail

    local dir = lower(trim("`direction'"))

    if "`dir'" == "" {
        if `mcid' < 0 {
            local dir "lower"
        }
        else {
            local dir "upper"
        }
    }
    else if !inlist("`dir'", "lower", "upper") {
        display as error ///
            "direction() must be either {bf:lower} or {bf:upper}"
        exit 198
    }

    // Mark observations included in calculation
    marksample touse

    // Create temporary cleaned variables
    tempvar te_clean sdir_clean

    // Treatment effect:
    // Negative and positive values are retained.
    // Missing values are treated as zero.

    quietly generate double `te_clean' = ///
        cond(missing(`te'), 0, `te') if `touse'

    // Standard deviation:
    // Negative or missing values are set to zero.
    // Positive values remain unchanged.
    // Original SDir variable is not modified.

    quietly generate double `sdir_clean' = ///
        cond(missing(`sdir') | `sdir' < 0, 0, `sdir') if `touse'

    // Calculate responder proportion when SDir > 0

    if "`dir'" == "upper" {

        // Upper-tail probability:
        // P(response >= MCID)
        // = 1 - Phi((MCID - TE) / SDir)

        quietly generate double `generate' = ///
            1 - normal((`mcid' - `te_clean') / `sdir_clean') ///
            if `touse' & `sdir_clean' > 0
    }
    else {

        // Lower-tail probability:
        // P(response <= MCID)
        // = Phi((MCID - TE) / SDir)

        quietly generate double `generate' = ///
            normal((`mcid' - `te_clean') / `sdir_clean') ///
            if `touse' & `sdir_clean' > 0
    }

    // Handle zero, negative and missing original SDir values
    // Deterministic classification when SDir = 0

    if "`dir'" == "upper" {

        quietly replace `generate' = ///
            cond(`te_clean' >= `mcid', 1, 0) ///
            if `touse' & `sdir_clean' == 0
    }
    else {

        quietly replace `generate' = ///
            cond(`te_clean' <= `mcid', 1, 0) ///
            if `touse' & `sdir_clean' == 0
    }

    // Replace remaining missing or zero results with zero
    quietly replace `generate' = 0 ///
        if `touse' & (missing(`generate') | `generate' == 0)

    // Format generated variable
    format `generate' %9.2f

    // Label generated variable
    label variable `generate' ///
        "Proportion of responders (MCID = `mcid', `dir' tail)"

    // Confirmation message
    display as text ///
        "Variable {bf:`generate'} created."
    display as text ///
        "Direction: {bf:`dir'}"
    display as text ///
        "MCID: {bf:`mcid'}"
    display as text ///
        "Negative and missing SDir values treated as zero."

end
