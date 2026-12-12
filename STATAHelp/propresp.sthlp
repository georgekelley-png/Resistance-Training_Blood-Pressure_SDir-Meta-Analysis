
{smcl}
{* *! version 1.8.0 05Dec2026}{...}
{title:propresp - Proportion of responders}

{marker syntax}{...}
{title:Syntax}

{p 8 16 2}
{cmd:propresp} {it:TE SDir} {ifin},
{cmd:MCID(}{it:real}{cmd:)}
{cmd:generate(}{it:newvar}{cmd:)}
[{cmd:direction(}{it:lower|upper}{cmd:)}
{cmd:replace}]

{pstd}
Exactly two numeric variables must be specified, in this order:

{p 8 12 2}
1. Treatment effect (TE).

{p 8 12 2}
2. Standard deviation of individual response (SDir).

{marker description}{...}
{title:Description}

{pstd}
{cmd:propresp} calculates the proportion of individuals classified
as responders relative to a minimum clinically important difference
(MCID), assuming normally distributed individual responses.

{pstd}
The calculation follows the approach described by Swinton et al.
(2018).

{pstd}
The generated variable contains proportions between zero and one.

{marker options}{...}
{title:Options}

{phang}
{cmd:MCID(}{it:real}{cmd:)} specifies the minimum clinically
important difference. Positive, zero and negative values are allowed.

{phang}
{cmd:generate(}{it:newvar}{cmd:)} specifies the name of the
new variable containing the calculated responder proportions.

{phang}
{cmd:direction(lower|upper)} specifies which tail of the normal
distribution is used.

{pmore}
{cmd:lower} calculates the proportion of individual responses
less than or equal to the MCID.

{pmore}
{cmd:upper} calculates the proportion of individual responses
greater than or equal to the MCID.

{pmore}
If omitted, the program automatically selects:

{pmore}
- Lower tail when MCID is negative.

{pmore}
- Upper tail when MCID is zero or positive.

{phang}
{cmd:replace} allows an existing output variable to be overwritten.

{marker calculations}{...}
{title:Calculations}

{pstd}
For a positive standard deviation:

{p 8 12 2}
Upper tail:

{p 12 12 2}
{it:P(response >= MCID) = 1 - Phi((MCID - TE)/SDir)}

{p 8 12 2}
Lower tail:

{p 12 12 2}
{it:P(response <= MCID) = Phi((MCID - TE)/SDir)}

{pstd}
Where Phi represents the cumulative standard normal distribution.

{marker negative}{...}
{title:Treatment of negative and missing values}

{pstd}
Treatment effect (TE):

{p 8 12 2}
Negative, zero and positive values are retained. Missing values
are treated as zero for calculation.

{pstd}
Minimum clinically important difference (MCID):

{p 8 12 2}
Negative, zero and positive values are permitted.

{pstd}
Standard deviation of individual response (SDir):

{p 8 12 2}
Positive values are retained.

{p 8 12 2}
Negative values are replaced with zero in a temporary calculation
variable.

{p 8 12 2}
Missing values are also treated as zero.

{pstd}
The original input variables are not modified.

{pstd}
When the cleaned standard deviation equals zero, deterministic
classification is applied:

{p 8 12 2}
Upper tail: responder proportion equals 1 when TE >= MCID,
and 0 otherwise.

{p 8 12 2}
Lower tail: responder proportion equals 1 when TE <= MCID,
and 0 otherwise.

{pstd}
Missing TE and SDir observations are included in the calculation
sample and treated as zero. Observations excluded by if or in
remain missing in the generated variable.

{marker examples}{...}
{title:Examples}

{pstd}
Example 1: Negative MCID with automatic lower-tail selection.

{phang2}
{cmd:. propresp TE SDir, MCID(-2) generate(resp)}

{pstd}
Example 2: Explicit lower-tail calculation.

{phang2}
{cmd:. propresp TE SDir, MCID(-2) generate(resp_lower) direction(lower)}

{pstd}
Example 3: Explicit upper-tail calculation.

{phang2}
{cmd:. propresp TE SDir, MCID(-2) generate(resp_upper) direction(upper)}

{pstd}
Example 4: Overwrite an existing output variable.

{phang2}
{cmd:. propresp TE SDir, MCID(-2) generate(resp) replace}

{pstd}
Example 5: Restrict calculation to selected observations.

{phang2}
{cmd:. propresp TE SDir if TE < 0, MCID(-2) generate(resp_negative)}

{pstd}
Example 6: Use an observation range.

{phang2}
{cmd:. propresp TE SDir in 1/10, MCID(-2) generate(resp_subset)}

{marker remarks}{...}
{title:Remarks}

{pstd}
Negative treatment effects and negative MCID values are valid and
are not converted to positive values or zero.

{pstd}
Only negative or missing standard deviations are converted to zero.

{pstd}
Setting a negative standard deviation to zero is a computational
safeguard. Users should investigate negative standard deviations
in the source data.

{marker references}{...}
{title:References}

{pstd}
Swinton et al. (2018). See the original publication for the
methodological description of the proportion of responders.

{marker author}{...}
{title:Author}

{pstd}
Dr. George A. Kelley{break}
Boise State University{break}
Boise, USA{break}
Email: {browse "mailto:georgekelley@boisestate.edu":georgekelley@boisestate.edu}{break}
GitHub: {browse "https://github.com":https://github.com}

{title:Version}

{pstd}
Version 1.8.0, 5 December 2026.

{pstd}
Compatible with Stata 16.0 and later.
</smcl>
