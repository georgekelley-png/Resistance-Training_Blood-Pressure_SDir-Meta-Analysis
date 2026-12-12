{smcl}
{* *! version 2.0.1  07dec2026}{...}
{vieweralsosee "[R] meta" "help meta"}{...}
{vieweralsosee "metan" "help metan"}{...}
{viewerjumpto "Syntax" "metan_pi##syntax"}{...}
{viewerjumpto "Description" "metan_pi##description"}{...}
{viewerjumpto "Options" "metan_pi##options"}{...}
{viewerjumpto "Examples" "metan_pi##examples"}{...}
{viewerjumpto "Stored results" "metan_pi##results"}{...}
{viewerjumpto "References" "metan_pi##references"}{...}
{viewerjumpto "Author" "metan_pi##author"}{...}
{viewerjumpto "Support" "metan_pi##support"}{...}
{p2colset 1 15 17 2}{...}
{p2col:{bf:metan_pi} {hline 2}}Postestimation prediction intervals after {cmd:metan}{p_end}
{p2colreset}{...}


{marker syntax}{...}
{title:Syntax}

{p 8 16 2}
{cmd:metan_pi} [{cmd:,} {it:options}]

{synoptset 25 tabbed}{...}
{synopthdr}
{synoptline}
{syntab:Main}
{synopt:{opt l:evel(#)}}set confidence/prediction level; default is {cmd:level(95)}{p_end}
{synopt:{opt ivh:et}}force Doi's inverse-variance heterogeneity (IVhet) model labeling{p_end}

{syntab:Transformations}
{synopt:{opt sqrt}}report signed square-root back-transformed estimates{p_end}
{synopt:{opt ftt}}report Freeman-Tukey double arcsine back-transformed proportions{p_end}
{synopt:{opt propo:rtion}}synonym for {opt ftt}{p_end}
{synopt:{opt hm:ean(#)}}specify Miller's harmonic mean sample size for {opt ftt} back-transformation{p_end}
{synopt:{opt rep:lace}}replace untransformed/FTT-scale results with transformed results{p_end}

{syntab:Export}
{synopt:{opt sav:ing(filename[, replace])}}save prediction interval results to a Stata dataset ({cmd:.dta}){p_end}
{synopt:{opt exp:ort(filename[, replace])}}export results table to Excel ({cmd:.xlsx}/{cmd:.xls}) or delimited text ({cmd:.csv}/{cmd:.txt}){p_end}
{synoptline}
{p2colreset}{...}


{marker description}{...}
{title:Description}

{pstd}
{cmd:metan_pi} is a postestimation command that computes prediction intervals following {helpb metan} for random-effects and Doi's inverse-variance heterogeneity ({cmd:ivhet}) meta-analyses. At least {it:k} = 3 studies are required so that degrees of freedom ({it:df} = {it:k} - 2) remain positive.

{pstd}
By default, {cmd:metan_pi} calculates the prediction interval on the estimation scale using a Student's {it:t} distribution with {it:k} - 2 degrees of freedom:

{p 8 8 2}
PI = {it:eff} {c +-} {it:t}_{df} * sqrt({it:se_eff}^2 + {it:tau}^2)

{pstd}
{cmd:metan_pi} automatically detects whether {cmd:metan} was run using an {cmd:ivhet} model or a Freeman-Tukey double arcsine ({cmd:ftt}) transformation via returned macros ({cmd:r(model)}, {cmd:r(method)}, {cmd:r(transform)}). When {opt ftt} or {opt proportion} is active, {cmd:metan_pi} back-transforms the pooled estimate and prediction interval bounds onto the proportion scale using the Doi and Xu (2021) inverse-variance effective sample size method by default, or Miller's (1978) harmonic mean when {opt hmean()} is specified.


{marker options}{...}
{title:Options}

{dlgtab:Main}

{phang}
{opt level(#)} specifies the coverage level, as a percentage, for the prediction interval. The default is {cmd:level(95)} or as set by {helpb set level}.

{phang}
{opt ivhet} explicitly flags the preceding estimation as Doi's inverse-variance heterogeneity model. This option is usually unnecessary because {cmd:metan_pi} auto-detects {cmd:ivhet} from {cmd:r(model)} or {cmd:r(method)}.

{dlgtab:Transformations}

{phang}
{opt sqrt} computes and displays signed square-root back-transformed estimates and prediction interval bounds alongside the untransformed results: {cmd:sign(x) * sqrt(abs(x))}. May not be combined with {opt ftt} or {opt proportion}.

{phang}
{opt ftt} and {opt proportion} are synonyms. They back-transform the Freeman-Tukey double arcsine (radian) pooled estimate and prediction interval onto the [0, 1] proportion scale. Unless {opt hmean()} is specified, back-transformation uses Doi and Xu's (2021) inverse-variance effective sample sizes ({it:N_eff} = 1/{it:se_eff}^2 for the pooled estimate and {it:N_eff_PI} = 1/({it:se_eff}^2 + {it:tau}^2) for the prediction bounds) with boundary stability checks. May not be combined with {opt sqrt}.

{phang}
{opt hmean(#)} specifies a positive scalar representing Miller's (1978) harmonic mean of study sample sizes to be used as the effective sample size in the inverse Freeman-Tukey transformation instead of Doi and Xu's inverse-variance weights.

{phang}
{opt replace} suppresses the display and export of the base (untransformed or FTT radian) scale and replaces the primary returned scalars ({cmd:r(eff)}, {cmd:r(pi_lb)}, {cmd:r(pi_ub)}) with the transformed values. Requires {opt sqrt}, {opt ftt}, or {opt proportion}.

{dlgtab:Export}

{phang}
{opt saving(filename[, replace])} saves the displayed prediction interval summary table as a Stata dataset ({cmd:.dta}). Specify {cmd:replace} inside the parentheses to overwrite an existing file.

{phang}
{opt export(filename[, replace])} exports the summary table to an external file. Files ending in {cmd:.xlsx} or {cmd:.xls} are written via {helpb export excel} with variable names in the first row; all other extensions (such as {cmd:.csv} or {cmd:.txt}) are written via {helpb export delimited}. Specify {cmd:replace} inside the parentheses to overwrite an existing file.


{marker examples}{...}
{title:Examples}

{pstd}Standard random-effects prediction interval after {cmd:metan}{p_end}
{phang2}{cmd:. metan logor selogor, random}{p_end}
{phang2}{cmd:. metan_pi}{p_end}

{pstd}90% prediction interval after an IVhet model{p_end}
{phang2}{cmd:. metan logor selogor, ivhet}{p_end}
{phang2}{cmd:. metan_pi, level(90)}{p_end}

{pstd}Proportion meta-analysis using Freeman-Tukey transformation (auto-detected) and Doi-Xu back-transformation{p_end}
{phang2}{cmd:. metan cases total, proportion ftt ivhet}{p_end}
{phang2}{cmd:. metan_pi}{p_end}

{pstd}Proportion meta-analysis using Miller's harmonic mean and replacing radian results{p_end}
{phang2}{cmd:. metan cases total, proportion ftt random}{p_end}
{phang2}{cmd:. metan_pi, hmean(142.5) replace}{p_end}

{pstd}Export results to Excel and save as a Stata dataset{p_end}
{phang2}{cmd:. metan_pi, export("pi_results.xlsx", replace) saving("pi_results.dta", replace)}{p_end}


{marker results}{...}
{title:Stored results}

{pstd}
{cmd:metan_pi} stores the following in {cmd:r()}:

{synoptset 20 tabbed}{...}
{p2col 5 20 24 2: Scalars}{p_end}
{synopt:{cmd:r(k)}}number of studies{p_end}
{synopt:{cmd:r(df)}}degrees of freedom ({it:k} - 2){p_end}
{synopt:{cmd:r(tau2)}}between-study variance (tau-squared){p_end}
{synopt:{cmd:r(se_pi)}}standard error of the prediction interval, sqrt({it:se_eff}^2 + {it:tau}^2){p_end}
{synopt:{cmd:r(level)}}prediction interval coverage level{p_end}
{synopt:{cmd:r(eff)}}pooled effect estimate (transformed if {opt replace} is specified){p_end}
{synopt:{cmd:r(pi_lb)}}lower bound of prediction interval (transformed if {opt replace} is specified){p_end}
{synopt:{cmd:r(pi_ub)}}upper bound of prediction interval (transformed if {opt replace} is specified){p_end}
{synopt:{cmd:r(eff_sqrt)}}signed square-root pooled estimate (when {opt sqrt} is specified without {opt replace}){p_end}
{synopt:{cmd:r(pi_lb_sqrt)}}signed square-root lower bound (when {opt sqrt} is specified without {opt replace}){p_end}
{synopt:{cmd:r(pi_ub_sqrt)}}signed square-root upper bound (when {opt sqrt} is specified without {opt replace}){p_end}
{synopt:{cmd:r(eff_prop)}}back-transformed pooled proportion (when {opt ftt}/{opt proportion} is active without {opt replace}){p_end}
{synopt:{cmd:r(pi_lb_prop)}}back-transformed lower proportion bound (when {opt ftt}/{opt proportion} is active without {opt replace}){p_end}
{synopt:{cmd:r(pi_ub_prop)}}back-transformed upper proportion bound (when {opt ftt}/{opt proportion} is active without {opt replace}){p_end}

{p2col 5 20 24 2: Macros}{p_end}
{synopt:{cmd:r(model)}}{cmd:Random-Effects} or {cmd:Doi IVhet}{p_end}
{p2colreset}{...}


{marker references}{...}
{title:References}

{phang}
Doi, S. A. R., J. J. Barendregt, S. Khan, L. Thalib, and G. M. Williams. 2015. Advances in the meta-analysis of heterogeneous clinical trials I: The inverse variance heterogeneity model. {it:Contemporary Clinical Trials} 45: 130-138.

{phang}
Doi, S. A. R., and C. Xu. 2021. The Freeman-Tukey double arcsine transformation for the meta-analysis of proportions: Recent criticisms were seriously misleading. {it:Journal of Evidence-Based Medicine} 14: 259-261.

{phang}
Higgins, J. P. T., S. G. Thompson, and D. J. Spiegelhalter. 2009. A re-evaluation of random-effects meta-analysis. {it:Journal of the Royal Statistical Society, Series A} 172: 137-159.

{phang}
Miller, J. J. 1978. The inverse of the Freeman-Tukey double arcsine transformation. {it:American Statistician} 32: 138.


{marker author}{...}
{title:Author}

{pstd}
Dr. George A. Kelley{break}
Boise State University{break}
Boise, USA{break}
Email: {browse "mailto:georgekelley@boisestate.edu":georgekelley@boisestate.edu}{break}
GitHub: {browse "https://github.com":https://github.com}


{marker support}{...}
{title:Support}

{pstd}
For bug reports, feature requests, or questions regarding {cmd:metan_pi}, please open an issue on GitHub or contact the author via email. When reporting an issue, please include your Stata version ({cmd:version}), {cmd:metan} version ({cmd:which metan}), and a minimal reproducible example.
{p_end}
