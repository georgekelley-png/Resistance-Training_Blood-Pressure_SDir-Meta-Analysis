{smcl}
{* *! version 1.0.0  30nov2026}{...}
{vieweralsosee "[R] meta" "help meta"}{...}
{vieweralsosee "metan" "help metan"}{...}
{viewerjumpto "Syntax" "metasqrt##syntax"}{...}
{viewerjumpto "Description" "metasqrt##description"}{...}
{viewerjumpto "Options" "metasqrt##options"}{...}
{viewerjumpto "Examples" "metasqrt##examples"}{...}
{viewerjumpto "Stored results" "metasqrt##results"}{...}
{title:Title}

{phang}
{bf:metasqrt} {hline 2} Post-estimation signed square root transformation for {cmd:metan} scalars


{marker syntax}{...}
{title:Syntax}

{p 8 17 2}
{cmd:metasqrt}
[{cmd:,} {it:options}]

{synoptset 24 tabbed}{...}
{synopthdr}
{synoptline}
{syntab:Main}
{synopt:{opth add:scalars(namelist)}}transform additional {cmd:r()} scalars produced by {cmd:metan}{p_end}
{synopt:{opth for:mat(%fmt)}}display format for numeric output; default is {cmd:%9.4f}{p_end}
{synopt:{opt noh:eader}}suppress table header and divider lines{p_end}

{syntab:Export}
{synopt:{cmdab:sav:ing(}{it:filename}[{cmd:, replace}]{cmd:)}}save original and transformed values to a Stata dataset ({cmd:.dta}){p_end}
{synopt:{cmdab:tab:le(}{it:filename}[{cmd:, replace}]{cmd:)}}export results table to Excel ({cmd:.xlsx}/{cmd:.xls}) or CSV ({cmd:.csv}){p_end}
{synoptline}


{marker description}{...}
{title:Description}

{pstd}
{cmd:metasqrt} is a post-estimation command designed to run immediately after the user-written {cmd:metan} command. It extracts {cmd:r(ES)}, {cmd:r(ci_low)}, {cmd:r(ci_upp)}, and {cmd:r(tau2)} from memory and applies a signed square root transformation:

{pmore}
{it:y} = sign({it:x}) * sqrt(|{it:x}|)

{pstd}
Negative scalar values are converted to positive prior to taking the square root, and the negative sign is reapplied afterward. Transformed values are displayed in the Results window, stored in {cmd:r()}, and optionally exported to a dataset or spreadsheet.


{marker options}{...}
{title:Options}

{dlgtab:Main}

{phang}
{opth addscalars(namelist)} specifies additional scalar names stored in {cmd:r()} by {cmd:metan} to transform alongside the four defaults (for example, {cmd:addscalars(seES Q)}).

{phang}
{opth format(%fmt)} sets the numeric display format for the printed table. The default is {cmd:%9.4f}.

{phang}
{opt noheader} suppresses the header and border lines in the Results window.

{dlgtab:Export}

{phang}
{cmd:saving(}{it:filename}[{cmd:, replace}]{cmd:)} saves a new Stata dataset containing three variables: {cmd:scalar}, {cmd:original}, and {cmd:transformed}.

{phang}
{cmd:table(}{it:filename}[{cmd:, replace}]{cmd:)} exports the results table directly to an Excel file (default) or a {cmd:.csv} file if the {cmd:.csv} extension is provided.


{marker examples}{...}
{title:Examples}

{pstd}Load Stata's built-in BCG vaccine meta-analysis dataset and generate signed log risk ratios (including negative values):{p_end}
{phang2}{cmd:. webuse bcg, clear}{p_end}
{phang2}{cmd:. gen logrr = ln((tpos/(tpos+tneg)) / (cpos/(cpos+cneg)))}{p_end}
{phang2}{cmd:. gen selogrr = sqrt(1/tpos - 1/(tpos+tneg) + 1/cpos - 1/(cpos+cneg))}{p_end}

{pstd}Run {cmd:metan} and transform the default scalars:{p_end}
{phang2}{cmd:. metan logrr selogrr, random nograph}{p_end}
{phang2}{cmd:. metasqrt}{p_end}

{pstd}Transform additional scalars, customize formatting, and export to Excel and Stata datasets:{p_end}
{phang2}{cmd:. metan logrr selogrr, random nograph}{p_end}
{phang2}{cmd:. metasqrt, addscalars(seES Q) format(%8.3f) saving(sqrt_results.dta, replace) table(sqrt_table.xlsx, replace)}{p_end}


{marker results}{...}
{title:Stored results}

{pstd}
{cmd:metasqrt} stores the following in {cmd:r()}:

{synoptset 20 tabbed}{...}
{p2col 5 20 24 2: Scalars}{p_end}
{synopt:{cmd:r(ES_sqrt)}}signed square root of {cmd:r(ES)}{p_end}
{synopt:{cmd:r(ci_low_sqrt)}}signed square root of {cmd:r(ci_low)}{p_end}
{synopt:{cmd:r(ci_upp_sqrt)}}signed square root of {cmd:r(ci_upp)}{p_end}
{synopt:{cmd:r(tau2_sqrt)}}signed square root of {cmd:r(tau2)}{p_end}
{synopt:{cmd:r(}{it:name}{cmd:_sqrt)}}signed square root of any additional scalar specified in {cmd:addscalars()}{p_end}
{synopt:{cmd:r(}{it:name}{cmd:_orig)}}original value of each processed scalar{p_end}
{p2colreset}{...}

{marker author}{...}
{title:Author}

{pstd}
Dr. George A. Kelley{break}
Boise State University{break}
Boise, USA{break}
Email: {browse "mailto:georgekelley@boisestate.edu":georgekelley@boisestate.edu}{break}
GitHub: {browse "https://github.com":https://github.com}

