{smcl}
{* *! version 1.0.0  02dec2026}{...}
{vieweralsosee "[R] generate" "help generate"}{...}
{vieweralsosee "[META] meta" "help meta"}{...}
{viewerjumpto "Syntax" "sdircalc##syntax"}{...}
{viewerjumpto "Description" "sdircalc##description"}{...}
{viewerjumpto "Options" "sdircalc##options"}{...}
{viewerjumpto "Generated variables" "sdircalc##variables"}{...}
{viewerjumpto "Examples" "sdircalc##examples"}{...}
{viewerjumpto "Author" "sdircalc##author"}{...}
{p2colset 1 17 19 2}{...}
{p2col:{bf:sdircalc} {hline 2}}Calculate standardized difference of individual response (SDir) and related statistics{p_end}
{p2colreset}{...}


{marker syntax}{...}
{title:Syntax}

{p 8 16 2}
{cmd:sdircalc} {it:n_int} {it:d_sd_int} {it:n_con} {it:d_sd_con} {ifin}{cmd:,} {opt gen:erate(stub)}

{synoptset 20 tabbed}{...}
{synopthdr}
{synoptline}
{syntab:Main}
{p2coldent :* {opt gen:erate(stub)}}create four new variables prefixed with {it:stub}{p_end}
{synoptline}
{p2colreset}{...}
{p 4 6 2}* {opt generate(stub)} is required.{p_end}


{marker description}{...}
{title:Description}

{pstd}
{cmd:sdircalc} calculates the standardized difference of individual response (SDir) and related variance statistics row by row across observations (such as individual studies in a meta-analysis). 

{pstd}
The command requires four numeric variables specified in exact positional order:
{p_end}
{phang2}1. {it:n_int}: sample size of the intervention group{p_end}
{phang2}2. {it:d_sd_int}: standard deviation of change (difference) in the intervention group{p_end}
{phang2}3. {it:n_con}: sample size of the control group{p_end}
{phang2}4. {it:d_sd_con}: standard deviation of change (difference) in the control group{p_end}


{marker options}{...}
{title:Options}

{dlgtab:Main}

{phang}
{opt generate(stub)} specifies the prefix (stub) used to name the four newly generated double-precision variables. None of the four resulting variable names may already exist in the dataset.


{marker variables}{...}
{title:Generated variables}

{pstd}
{cmd:sdircalc} creates four new variables using the specified {it:stub}:

{synoptset 20 tabbed}{...}
{synopthdr:Variable}
{synoptline}
{synopt:{it:stub}{bf:_diff}}Difference in standard deviations ({it:d_sd_int} - {it:d_sd_con}){p_end}
{synopt:{it:stub}{bf:_sd}}Signed square root of the difference in squared SDs (SDir){p_end}
{synopt:{it:stub}{bf:_var}}Signed variance (signed squared value of {it:stub}_sd){p_end}
{synopt:{it:stub}{bf:_se}}Standard error of the variance difference{p_end}
{synoptline}
{p2colreset}{...}


{marker examples}{...}
{title:Examples}

{pstd}Setup example dataset with 4 studies (Stata 16.0+){p_end}
{phang2}{cmd:. clear}{p_end}
{phang2}{cmd:. input study n_int sd_int n_con sd_con}{p_end}
{phang2}1 30 4.5 30 3.2{p_end}
{phang2}2 45 5.1 42 5.8{p_end}
{phang2}3 25 3.9 25 3.9{p_end}
{phang2}4 60 6.2 58 4.1{p_end}
{phang2}{cmd:. end}{p_end}

{pstd}Calculate SDir and related statistics with prefix {bf:res}{p_end}
{phang2}{cmd:. sdircalc n_int sd_int n_con sd_con, generate(res)}{p_end}

{pstd}List the generated variables{p_end}
{phang2}{cmd:. list study res_diff res_sd res_var res_se}{p_end}

{pstd}Restrict calculation to studies with intervention sample size greater than 25{p_end}
{phang2}{cmd:. sdircalc n_int sd_int n_con sd_con if n_int > 25, gen(sub)}{p_end}


{marker author}{...}
{title:Author}

{pstd}
Dr. George A. Kelley{break}
Boise State University{break}
Boise, USA{break}
Email: {browse "mailto:georgekelley@boisestate.edu":georgekelley@boisestate.edu}{break}
GitHub: {browse "https://github.com":https://github.com}


