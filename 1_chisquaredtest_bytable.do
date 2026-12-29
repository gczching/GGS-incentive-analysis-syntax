/*------------------------------------------------------------------------------
Author	: Grace Chang
Syntax description: 
- Incentive analysis chi-squared tests
- By incentives:
	- Stage 1 (10 vs 15 vs 20)
	- Stage 2 (15 vs 20)
- Stage 1 and Stage 2
- Stage 1 20 vs Stage 2 20
* Updated 24/03/2026
------------------------------------------------------------------------------*/

* Please adjust directory accordingly 
	global root 	"C:\Users\User\OneDrive - University of Southampton\UKGGS\Data\"	
	
	use "~\OneDrive - University of Southampton\Project_Surveylength\statafile\temp\ggs_internal_clean", clear
	
	* Create binary variable to compare GBP20 in Stage 1 and Stage 2
	keep if NCOutCome==110 
	encode Stage, gen(stage)
	
	g stage_voucher=1 		if stage==1 & voucher==3
	replace stage_voucher=2 if stage==2 & voucher==3
	label var stage_voucher "Comparing GBP20 across stages"
	label define stage_voucher 1"Stage 1 GBP20" 2"Stage 2 GBP20"
	
	* Check responses by incentive levels and IMD 10%
	ta IMD10 stage 
	
	* Disability: Limitation of daily activities
	g disability=WEL04 if WEL04>0
	label define disability_L 1"Daily activities severely limited" 2"Daily activities moderately limited" 3"Not limited"
	label values disability disability_L 
	
	* Income
	* Net household income: Refused or DK is about 17%
	
	g 		hhnetincome=1 if INC06>=4301 & INC06<=4303
	replace hhnetincome=2 if INC06>=4304 & INC06<=4305
	replace hhnetincome=3 if INC06>=4306 & INC06<=4308
	label var hhnetincome "Total household net income, last 12 months"
	label define hhnetincome_L 1"<£4,999 - £19,999" 2"£20,000 - £59,999" 3"£60,000 - >£100,000"
	label values hhnetincome hhnetincome_L 
	
	* Can make ends meet: RTa or DK is about 6%
	g 		diff_endsmeet=1 if INC03>=1 & INC03<=3
	replace diff_endsmeet=0 if INC03>=4 & INC03<=6
	label define diff_L 1"At least some difficulty" 0"Fairly-very easily"
	label values diff_endsmeet diff_L 
	label var diff_endsmeet "Has difficulty making ends meet"
	
	* Activity status (not sure how to properly categorise as economically active or not)
	g actstat=1			if DEM06==2 | DEM06==3
	replace actstat=2	if DEM06==5
	replace actstat=3	if actstat==. & DEM06>0
	label define actstat 1"Employed" 2"Unemployed" 3"Inactive/other"
	label values actstat actstat 
	label var actstat "Activity status"
	
	* Ages
	g ages=1 		if age>=18 & age<=29
	replace ages=2 	if age>=30 & age<=39
	replace ages=3 	if age>=40 & age<=49
	replace ages=4	if age>=50 & age<=59
	label define ages_L 1"18-29" 2"30-39" 3"40-49" 4"50-59"
	label values ages ages_L 
	label var ages "Age group"
	
	* Detailed ethnicity
	g ethnic_grp=1 			if Cnt_ATT_4308==1
	replace ethnic_grp=2 	if Cnt_ATT_4308==3 | Cnt_ATT_4308==5
	replace ethnic_grp=3	if Cnt_ATT_4308==4
	replace ethnic_grp=4	if Cnt_ATT_4308==2
	replace ethnic_grp=5	if Cnt_ATT_4308==6 | Cnt_ATT_4308==7
	label define ethnic_grp_L 1"White" 2"Asian/Chinese" 3"Black/ African/ Caribbean" 4"Mixed" 5"Arab & Others"
	label values ethnic_grp ethnic_grp_L
	label var ethnic_grp "Detailed ethnicity"
	
	* RECATEGORISE EDU-UNI FOR REPRESENTATIVENESS PAPER 
	drop edu_uni
	g edu_uni=1			if DEM07>=6 & DEM07<=8
	replace edu_uni=2	if DEM07==4303 | DEM07==4304
	replace edu_uni=3 	if DEM07>=4301 & DEM07<=4302
	label define edu_uni_L 1"Bachelor's equivalent or higher" 2"Secondary up to age 16/further post-16 education" 3"Some secondary or below", replace
	label values edu_uni edu_uni_L	
	
	* Household size in categories
	g hhsizegroup=1			if hhsize==1
	replace hhsizegroup=2	if hhsize==2
	replace hhsizegroup=3 	if hhsize==3
	replace hhsizegroup=4	if hhsize>=4 & hhsize<=12
	
	* Numbiol
	g numbiolgrp=0			if numbiol==0
	replace numbiolgrp=1	if numbiol==1
	replace numbiolgrp=2	if numbiol==2
	replace numbiolgrp=3 	if numbiol>=3 & numbiol<=6
	
	* Subjective health
	g 		genhealth=1 if WEL02>=1 & WEL02<=2
	replace genhealth=2	if WEL02==3
	replace genhealth=3 if WEL02>=4 & WEL02<=5
	label define genhealth_L 1"Very good or good" 2"Fair" 3"Bad or very bad"
	label values genhealth genhealth_L

	* Categories in these activities not nec the same as the representativeness 
	global binaryvar 		sex white haspartner urbanrural bornUK ///
							loneparent diff_endsmeet  
							
	*global binaryvar 		sex white haspartner urbanrural bornUK ///
							*loneparent diff_endsmeet IMD10 <--- original binaryvar
							
	global categoricalvar1 	edu_uni ages hh_size hhnetincome ///
							actstat disability genhealth ///
							surv_use surv_diff surv_dur consent_cat  
	
	cd "C:\Users\User\Dropbox\soton_rep\incentives\"
	
	tempfile data
	save `data'
*---------------------------------------------------------------------------------
	
	*=========================================================*	
* Cross-tabs reporting frequency, expected frequency, and adjusted residuals 
* Note that because I cannot output -tabchi,a- to excel, I have three sets of loops
* 1. Loop for binary groups
* 2. Loop for groups that have categories of 0-n
* 3. Loop for groups that have categories of 1-n
* This is because I have not efficiently worked out how to insert conditions within the loop
* as I am working with matrices, they need specific shapes 

* Can cross check against tabchi `var' voucher, a which does not output onto excel
* Exporting o=observed, e=expected, and calculating adjusted residuals

	*=========================================================*
	* 	Tables: Differences across stages (IMD10% comparison) 
	*=========================================================*
	** TABLE X 
	***********
	use `data', clear
	keep if IMD10==1
	
	* For binary categories 
	foreach var of varlist 	$binaryvar {
	mat drop _all
	
	tab `var' stage,  matcell(o) 
	scalar a=r(N)
	
	* Create matrices of 1 to calc. adjusted residuals
	mat m1=1\1
	mat m2=1,1
	
	* Calculate the rowsum
	forval i=0/1			{
	ta  `var'  stage if `var'==`i' 
	mat row_`i'=r(N)
	}
	mat rowall=row_0\row_1
	
	* Calculate the colsum (always 2)
	forval i=1/2			{
		ta  `var'  stage if stage==`i'
		mat col_stage`i'=r(N)
	}
	mat col_stage=col_stage1, col_stage2
	
	* Create matrix for expected observations 
	mat mult=(rowall*col_stage)
	mat e   = mult/a
	
	* Create d1 and d2
	mat d1=m1-(rowall/a)
	mat d2=m2-(col_stage/a)
	mat e1=d1*d2
	
	* Multiply each cell in e1 to corresponding cell in expected frequencies matrix 'e'
	tab  `var'  stage,  matcell(o) 
	matlist o
	return list
	mat adj=J(r(r), r(c), 0)
	mat res=J(r(r), r(c), 0)
	local rw=`r(r)'
	local cl=`r(c)'
	forvalues r = 1/`rw' 		{
		forvalues c = 1/`cl' 	{
		matrix adj[`r',`c']= sqrt(e[`r',`c']*e1[`r',`c'])
		matrix res[`r',`c']= (o[`r',`c']-e[`r',`c'])/adj[`r',`c']
		mat res`r'=res[`r',1], res[`r',2]
	}
	}

	* Take rows out of each observed and expected frequencies 
	tab `var' stage,  matcell(o) 
	matrix list o
	local rw=`r(r)'
	local cl=`r(c)'
	forvalues r = 1/`rw' 		{
		forvalues c = 1/`cl' 	{
		mat o`r'=o[`r',1], o[`r',2]
		mat e`r'=e[`r',1], e[`r',2]
	}
	}
							
	*Total matrix
	mat all_`var'=o1\e1\res1\o2\e2\res2
	
	* Put into excel
	putexcel clear
	putexcel set CHAR_stageIMD.xlsx, modify sheet("`var'")
	* Labels depending on variable
	putexcel B2="`:label (`var') 0'" B5="`:label (`var') 1'"
	putexcel C2=matrix(all_`var'), nformat(number_d2)
	putexcel C1="Stage1" D1="Stage2" 
	putexcel A2="Observed" A3="Expected" A4="Adjusted residuals"
	putexcel A5="Observed" A6="Expected" A7="Adjusted residuals"
	putexcel I2="Pearson's chi2"  J1="Chi-square" K1="p-value"
	tabchi `var' stage, a
	putexcel J2=`r(chi2)', nformat(0.00)
	putexcel K2=`r(p)', nformat(0.00)
	putexcel I3="Likelihood ratio chi2" 
	putexcel J3=`r(chi2_lr)', nformat(0.00)
	putexcel K3=`r(p_lr)', nformat(0.00)
	}
	
	*=========================================================*
	* For categorical variables starting from "1"
	
	foreach var of varlist $categoricalvar1	 {
	mat drop _all	
	tab `var' stage,  matcell(o) 
	scalar a=r(N)
	
	* Create matrices of 1 to calc. adjusted residuals
	mat m2=1,1
	* Calculate the rowsum
	tab `var' stage,  matcell(o) 
	matrix list o
	local rw=`r(r)'
	forval i=1/`rw'	{
	ta  `var'  stage if `var'==`i' 
	mat row_`i'=r(N)
	}
	// Three categories
		if "`var'"== "edu_uni" | "`var'"== "actstat" | "`var'" == "disability" | "`var'"== "genhealth" | "`var'" == "hhnetincome" | "`var'"=="surv_use" | "`var'"=="surv_diff" | "`var'"=="surv_dur" | "`var'"=="consent_cat"   {
			mat rowall=row_1\row_2\row_3
		}
	// Five categoriess
		else if "`var'" == "ethnic_grp" {
			mat rowall=row_1\row_2\row_3\row_4\row_5
		}
	// Four categories
		else							{
			mat rowall=row_1\row_2\row_3\row_4
		}
	* Calculate the colsum
	forval i=1/2{
		ta  `var'  stage if stage==`i'
		mat col_stage`i'=r(N)
		}
	mat col_stage=col_stage1, col_stage2
	
	* Create matrix for expected observations 
	mat mult=(rowall*col_stage)
	mat e   = mult/a
	
	* Create d1 and d2
		if "`var'"== "edu_uni" | "`var'"== "actstat" | "`var'" == "disability" | "`var'" == "genhealth" | "`var'" == "hhnetincome" | "`var'"=="surv_use" | "`var'"=="surv_diff" | "`var'"=="surv_dur" | "`var'"=="consent_cat"   {
	mat m11=1\1\1				
	mat d1=m11-(rowall/a)
	}
	else if "`var'" == "ethnic_grp" {
	mat m12=1\1\1\1\1
	mat d1=m12-(rowall/a)
		}	
	else						{
	mat m1=1\1\1\1
	mat d1=m1-(rowall/a)
	}
	mat d2=m2-(col_stage/a)
	mat e1=d1*d2
	
	* Multiply each cell in e1 to corresponding cell in expected frequencies matrix 'e'
	tab  `var'  stage,  matcell(o) 
	matlist o
	return list
	mat adj=J(r(r), r(c), 0)
	mat res=J(r(r), r(c), 0)
	local rw=`r(r)'
	local cl=`r(c)'
	forvalues r = 1/`rw' 		{
		forvalues c = 1/`cl' 	{
		matrix adj[`r',`c']= sqrt(e[`r',`c']*e1[`r',`c'])
		matrix res[`r',`c']= (o[`r',`c']-e[`r',`c'])/adj[`r',`c']
		mat res`r'=res[`r',1], res[`r',2]
	}
	}
	* Take rows out of each observed and expected frequencies 
	tab `var' stage,  matcell(o) 
	matrix list o
	local rw=`r(r)'
	local cl=`r(c)'
	forvalues r = 1/`rw' 		{
		forvalues c = 1/`cl' 	{
		mat o`r'=o[`r',1], o[`r',2]
		mat e`r'=e[`r',1], e[`r',2]
	}
	}
	
	*Total matrix
		if "`var'"== "edu_uni" | "`var'"== "actstat" | "`var'" == "disability" | "`var'" =="genhealth" | "`var'" == "hhnetincome" | "`var'"=="surv_use" | "`var'"=="surv_diff" | "`var'"=="surv_dur" | "`var'"=="consent_cat"  	{
	mat all_`var'=o1\e1\res1\o2\e2\res2\o3\e3\res3	
	}
	else if "`var'" == "ethnic_grp"					{
	 mat all_`var'=o1\e1\res1\o2\e2\res2\o3\e3\res3\o4\e4\res4\o5\e5\res5 
	}
	else						{
	mat all_`var'=o1\e1\res1\o2\e2\res2\o3\e3\res3\o4\e4\res4
	}
	* Put into excel
	putexcel clear
	putexcel set CHAR_stageIMD.xlsx, modify sheet("`var'")
		if "`var'"== "edu_uni" | "`var'"== "actstat" | "`var'" == "disability" | "`var'" == "genhealth" | "`var'" == "hhnetincome" | "`var'"=="surv_use" | "`var'"=="surv_diff" | "`var'"=="surv_dur" | "`var'"=="consent_cat" 	{
		putexcel B2="`:label (`var') 1'" B5="`:label (`var') 2'" B8="`:label (`var') 3'" 
	}
	else if "`var'" == "ethnic_grp"	{
	    putexcel B2="`:label (`var') 1'" B5="`:label (`var') 2'" B8="`:label (`var') 3'" B11="`:label (`var') 4'" B14="`:label (`var') 5'" 
	}
	else		{
		putexcel B2="`:label (`var') 1'" B5="`:label (`var') 2'" B8="`:label (`var') 3'" B11="`:label (`var') 4'"
	}
	putexcel C2=matrix(all_`var'), nformat(number_d2)
	putexcel C1="Stage1" D1="Stage2" 
	putexcel A2="Observed" A3="Expected" A4="Adjusted residuals"
	putexcel A5="Observed" A6="Expected" A7="Adjusted residuals"
	putexcel A8="Observed" A9="Expected" A10="Adjusted residuals"
	putexcel A11="Observed" A12="Expected" A13="Adjusted residuals"
	putexcel I2="Pearson's chi2"  J1="Chi-square" K1="p-value"
	tabchi `var' stage, a
	putexcel J2=`r(chi2)', nformat(0.00)
	putexcel K2=`r(p)', nformat(0.00)
	putexcel I3="Likelihood ratio chi2" 
	putexcel J3=`r(chi2_lr)', nformat(0.00)
	putexcel K3=`r(p_lr)', nformat(0.00)
	}
	
	*=========================================================*
	* For categorical variables starting from "0"
	
	foreach var of varlist numbiochild {
	mat drop _all
	
	tab `var' stage,  matcell(o) 
	scalar a=r(N)
	
	* Create matrices of 1 to calc. adjusted residuals
	mat m1=1\1\1
	mat m2=1,1
	
	* Calculate the rowsum
	tab `var' stage,  matcell(o) 
	matrix list o
	local rw=`r(r)'
	forval i=0/`rw'	{
	ta  `var'  stage if `var'==`i' 
	mat row_`i'=r(N)
	}
	mat rowall=row_0\row_1\row_2

	* Calculate the colsum
	forval i=1/2	{
		ta  `var'  stage if stage==`i'
		mat col_stage`i'=r(N)
	}
	mat col_stage=col_stage1, col_stage2
	
	* Create matrix for expected observations 
	mat mult=(rowall*col_stage)
	mat e   = mult/a
	
	* Create d1 and d2
	mat d1=m1-(rowall/a)
	mat d2=m2-(col_stage/a)
	mat e1=d1*d2
	
	* Multiply each cell in e1 to corresponding cell in expected frequencies matrix 'e'
	tab  `var'  stage,  matcell(o) 
	matlist o
	return list
	mat adj=J(r(r), r(c), 0)
	mat res=J(r(r), r(c), 0)
	local rw=`r(r)'
	local cl=`r(c)'
	forvalues r = 1/`rw' 		{
		forvalues c = 1/`cl' 	{
		matrix adj[`r',`c']= sqrt(e[`r',`c']*e1[`r',`c'])
		matrix res[`r',`c']= (o[`r',`c']-e[`r',`c'])/adj[`r',`c']
		mat res`r'=res[`r',1], res[`r',2]
	}
	}
	
	* Take rows out of each observed and expected frequencies 
	tab `var' stage,  matcell(o) 
	matrix list o
	local rw=`r(r)'
	local cl=`r(c)'
	forvalues r = 1/`rw' 		{
		forvalues c = 1/`cl' 	{
		mat o`r'=o[`r',1], o[`r',2]
		mat e`r'=e[`r',1], e[`r',2]
	}
	}
	
	*Total matrix 
		mat all_`var'=o1\e1\res1\o2\e2\res2\o3\e3\res3

	* Put into excel
	putexcel clear
	putexcel set CHAR_stageIMD.xlsx, modify sheet("`var'")
	if "`var'"=="numbiochild"	{
		putexcel B2="No children" B5="1 child" B8="2 children" B11="3 or more"
	}
	putexcel C2=matrix(all_`var'), nformat(number_d2)
	putexcel C1="Stage1" D1="Stage2"   
	putexcel A2="Observed" A3="Expected" A4="Adjusted residuals"
	putexcel A5="Observed" A6="Expected" A7="Adjusted residuals"
	putexcel A8="Observed" A9="Expected" A10="Adjusted residuals"
	putexcel A11="Observed" A12="Expected" A13="Adjusted residuals"
	putexcel I2="Pearson's chi2"  J1="Chi-square" K1="p-value"
	tabchi `var' stage, a
	putexcel J2=`r(chi2)', nformat(0.00)
	putexcel K2=`r(p)', nformat(0.00)
	putexcel I3="Likelihood ratio chi2" 
	putexcel J3=`r(chi2_lr)', nformat(0.00)
	putexcel K3=`r(p_lr)', nformat(0.00)
	}
XOXO LOOKING AT DEMO DIFF ACROSS STAGES ONLY FOR IMD10%






	*=========================================================*
	* 	Tables: Differences within Stage 1 (10, 15 and 20) 
	*=========================================================*
	** TABLE 2 
	***********
	keep if stage==1

	* For binary categories 
	foreach var of varlist $binaryvar  {
	mat drop _all
	
	tab `var' voucher,  matcell(o) 
	scalar a=r(N)
	
	* Create matrices of 1 to calc. adjusted residuals
	mat m1=1\1
	mat m2=1,1,1
	
	* Calculate the rowsum
	forval i=0/1			{
	ta  `var'  voucher if `var'==`i' 
	mat row_`i'=r(N)
	}
	mat rowall=row_0\row_1
	
	* Calculate the colsum (always 3)
	forval i=1/3			{
		ta  `var'  voucher if voucher==`i'
		mat col_vouch`i'=r(N)
	}
	mat col_vouch=col_vouch1, col_vouch2, col_vouch3
	
	* Create matrix for expected observations 
	mat mult=(rowall*col_vouch)
	mat e   = mult/a
	
	* Create d1 and d2
	mat d1=m1-(rowall/a)
	mat d2=m2-(col_vouch/a)
	mat e1=d1*d2
	
	* Multiply each cell in e1 to corresponding cell in expected frequencies matrix 'e'
	tab  `var'  voucher,  matcell(o) 
	matlist o
	return list
	mat adj=J(r(r), r(c), 0)
	mat res=J(r(r), r(c), 0)
	local rw=`r(r)'
	local cl=`r(c)'
	forvalues r = 1/`rw' 		{
		forvalues c = 1/`cl' 	{
		matrix adj[`r',`c']= sqrt(e[`r',`c']*e1[`r',`c'])
		matrix res[`r',`c']= (o[`r',`c']-e[`r',`c'])/adj[`r',`c']
		mat res`r'=res[`r',1], res[`r',2], res[`r',3]
	}
	}

		
	* Take rows out of each observed and expected frequencies 
	tab `var' voucher,  matcell(o) 
	matrix list o
	local rw=`r(r)'
	local cl=`r(c)'
	forvalues r = 1/`rw' 		{
		forvalues c = 1/`cl' 	{
		mat o`r'=o[`r',1], o[`r',2], o[`r',3]
		mat e`r'=e[`r',1], e[`r',2], e[`r',3]
	}
	}
	
	*Total matrix
	mat all_`var'=o1\e1\res1\o2\e2\res2
	
	* Put into excel
	putexcel clear
	putexcel set IA_Stage1.xlsx, modify sheet("`var'")
	* Labels depending on variable
	putexcel B2="`:label (`var') 0'" B5="`:label (`var') 1'"
	putexcel C2=matrix(all_`var'), nformat(number_d2)
	putexcel C1="£10" D1="£15" E1="£20"
	putexcel A2="Observed" A3="Expected" A4="Adjusted residuals"
	putexcel A5="Observed" A6="Expected" A7="Adjusted residuals"
	tabchi `var' voucher, a
	putexcel G2="Pearson's chi2"  H1="Chi-square" I1="p-value"
	putexcel H2=`r(chi2)', nformat(0.00)
	putexcel I2=`r(p)', nformat(0.00)
	putexcel G3="Likelihood ratio chi2" 
	putexcel H3=`r(chi2_lr)', nformat(0.00)
	putexcel I3=`r(p_lr)', nformat(0.00)
	}
	
	*=========================================================*
	* For categorical variables starting from "1"
	
	foreach var of varlist $categoricalvar1	 {
	mat drop _all
	tab `var' voucher,  matcell(o) 
	scalar a=r(N)
	
	* Create matrices of 1 to calc. adjusted residuals
	mat m2=1,1,1
	
	* Calculate the rowsum
	tab `var' stage,  matcell(o) 
	matrix list o
	local rw=`r(r)'
	forval i=1/`rw'	{
	ta  `var'  stage if `var'==`i' 
	mat row_`i'=r(N)
	}
	// Three categories
		if "`var'"== "edu_uni" | "`var'"== "actstat"	| "`var'" == "disability" | "`var'"== "genhealth" | "`var'" == "hhnetincome" | "`var'"=="surv_use" | "`var'"=="surv_diff" | "`var'"=="surv_dur" | "`var'"=="consent_cat"  {
			mat rowall=row_1\row_2\row_3
		}
	// Five categoriess
		else if "`var'" == "ethnic_grp" {
			mat rowall=row_1\row_2\row_3\row_4\row_5
		}
	// Four categories
		else							{
			mat rowall=row_1\row_2\row_3\row_4
		}
	* Calculate the colsum
	forval i=1/3		{
		ta  `var'  voucher if voucher==`i'
		mat col_vouch`i'=r(N)
		}
	mat col_vouch=col_vouch1, col_vouch2, col_vouch3
	
	* Create matrix for expected observations 
	mat mult=(rowall*col_vouch)
	mat e   = mult/a
	
	* Create d1 and d2
		if "`var'"== "edu_uni" | "`var'"== "actstat"	| "`var'" == "disability" | "`var'" == "genhealth" | "`var'" == "hhnetincome" | "`var'"=="surv_use" | "`var'"=="surv_diff" | "`var'"=="surv_dur" | "`var'"=="consent_cat"   {
	mat m11=1\1\1				
	mat d1=m11-(rowall/a)
	}
	else if "`var'" == "ethnic_grp" 	{
	mat m12=1\1\1\1\1
	mat d1=m12-(rowall/a)
	}	
	else								{
	mat m1=1\1\1\1
	mat d1=m1-(rowall/a)
	}
	mat d2=m2-(col_vouch/a)
	mat e1=d1*d2
	
	* Multiply each cell in e1 to corresponding cell in expected frequencies matrix 'e'
	tab  `var'  voucher,  matcell(o) 
	matlist o
	return list
	mat adj=J(r(r), r(c), 0)
	mat res=J(r(r), r(c), 0)
	local rw=`r(r)'
	local cl=`r(c)'
	forvalues r = 1/`rw' 		{
		forvalues c = 1/`cl' 	{
		matrix adj[`r',`c']= sqrt(e[`r',`c']*e1[`r',`c'])
		matrix res[`r',`c']= (o[`r',`c']-e[`r',`c'])/adj[`r',`c']
		mat res`r'=res[`r',1], res[`r',2], res[`r',3]
	}
	}
	
	* Take rows out of each observed and expected frequencies 
	tab `var' voucher,  matcell(o) 
	matrix list o
	local rw=`r(r)'
	local cl=`r(c)'
	forvalues r = 1/`rw' 		{
		forvalues c = 1/`cl' 	{
		mat o`r'=o[`r',1], o[`r',2], o[`r',3]
		mat e`r'=e[`r',1], e[`r',2], e[`r',3]
	}
	}
	
	*Total matrix
		if "`var'"== "edu_uni" | "`var'"== "actstat"	| "`var'" == "disability" | "`var'" == "genhealth" | "`var'" == "hhnetincome" | "`var'"=="surv_use" | "`var'"=="surv_diff" | "`var'"=="surv_dur" | "`var'"=="consent_cat" 	{
	mat all_`var'=o1\e1\res1\o2\e2\res2\o3\e3\res3	
	}
	else if "`var'" == "ethnic_grp"					{
	 mat all_`var'=o1\e1\res1\o2\e2\res2\o3\e3\res3\o4\e4\res4\o5\e5\res5 
	}
	else						{
	mat all_`var'=o1\e1\res1\o2\e2\res2\o3\e3\res3\o4\e4\res4
	}
	* Put into excel
	putexcel clear
	putexcel set IA_Stage1.xlsx, modify sheet("`var'")
		if "`var'"== "edu_uni" | "`var'"== "actstat"	| "`var'" == "disability" | "`var'" == "genhealth" | "`var'" == "hhnetincome" | "`var'"=="surv_use" | "`var'"=="surv_diff" | "`var'"=="surv_dur" | "`var'"=="consent_cat" 	{
		putexcel B2="`:label (`var') 1'" B5="`:label (`var') 2'" B8="`:label (`var') 3'" 
	}
	else if "`var'" == "ethnic_grp"		{
	    putexcel B2="`:label (`var') 1'" B5="`:label (`var') 2'" B8="`:label (`var') 3'" B11="`:label (`var') 4'" B14="`:label (`var') 5'" 
	}
	else		{
		putexcel B2="`:label (`var') 1'" B5="`:label (`var') 2'" B8="`:label (`var') 3'" B11="`:label (`var') 4'"
	}
	putexcel C2=matrix(all_`var'), nformat(number_d2)
	putexcel C1="£10" D1="£15" E1="£20"
	putexcel A2="Observed" A3="Expected" A4="Adjusted residuals"
	putexcel A5="Observed" A6="Expected" A7="Adjusted residuals"
	putexcel A8="Observed" A9="Expected" A10="Adjusted residuals"
	putexcel A11="Observed" A12="Expected" A13="Adjusted residuals"
	tabchi `var' voucher, a
	putexcel G2="Pearson's chi2" H1="Chi-square" I1="p-value"
	putexcel H2=`r(chi2)', nformat(0.00)
	putexcel I2=`r(p)', nformat(0.00)
	putexcel G3="Likelihood ratio chi2" 
	putexcel H3=`r(chi2_lr)', nformat(0.00)
	putexcel I3=`r(p_lr)', nformat(0.00)
	}
	
	*=========================================================*
	* For categorical variables starting from "0"
	
	foreach var of varlist numbiochild {
	mat drop _all
	
	tab `var' voucher,  matcell(o) 
	scalar a=r(N)
	
	* Create matrices of 1 to calc. adjusted residuals
	mat m1=1\1\1
	mat m2=1,1,1
	
	* Calculate the rowsum
	tab `var' voucher,  matcell(o) 
	matrix list o
	local rw=`r(r)'
	forval i=0/`rw'	{
	ta  `var'  voucher if `var'==`i' 
	mat row_`i'=r(N)
	}
	mat rowall=row_0\row_1\row_2

	* Calculate the colsum
	forval i=1/3{
		ta  `var'  voucher if voucher==`i'
		mat col_vouch`i'=r(N)
	}
	mat col_vouch=col_vouch1, col_vouch2, col_vouch3
	
	* Create matrix for expected observations 
	mat mult=(rowall*col_vouch)
	mat e   = mult/a
	
	* Create d1 and d2
	mat d1=m1-(rowall/a)
	mat d2=m2-(col_vouch/a)
	mat e1=d1*d2
	
	* Multiply each cell in e1 to corresponding cell in expected frequencies matrix 'e'
	tab  `var'  voucher,  matcell(o) 
	matlist o
	return list
	mat adj=J(r(r), r(c), 0)
	mat res=J(r(r), r(c), 0)
	local rw=`r(r)'
	local cl=`r(c)'
	forvalues r = 1/`rw' 		{
		forvalues c = 1/`cl' 	{
		matrix adj[`r',`c']= sqrt(e[`r',`c']*e1[`r',`c'])
		matrix res[`r',`c']= (o[`r',`c']-e[`r',`c'])/adj[`r',`c']
		mat res`r'=res[`r',1], res[`r',2], res[`r',3]
	}
	}
	
	* Take rows out of each observed and expected frequencies 
	tab `var' voucher,  matcell(o) 
	matrix list o
	local rw=`r(r)'
	local cl=`r(c)'
	forvalues r = 1/`rw' 		{
		forvalues c = 1/`cl' 	{
		mat o`r'=o[`r',1], o[`r',2], o[`r',3]
		mat e`r'=e[`r',1], e[`r',2], e[`r',3]
	}
	}
	
	*Total matrix 
		mat all_`var'=o1\e1\res1\o2\e2\res2\o3\e3\res3

	* Put into excel
	putexcel clear
	putexcel set IA_Stage1.xlsx, modify sheet("`var'")
	if "`var'"=="numbiochild"	{
		putexcel B2="No children" B5="1 child" B8="2 children" B11="3 or more"
	}
	putexcel C2=matrix(all_`var'), nformat(number_d2)
	putexcel C1="£10" D1="£15" E1="£20"
	putexcel A2="Observed" A3="Expected" A4="Adjusted residuals"
	putexcel A5="Observed" A6="Expected" A7="Adjusted residuals"
	putexcel A8="Observed" A9="Expected" A10="Adjusted residuals"
	putexcel A11="Observed" A12="Expected" A13="Adjusted residuals"
	tabchi `var' voucher, a
	putexcel G2="Pearson's chi2"  H1="Chi-square" I1="p-value"
	putexcel H2=`r(chi2)', nformat(0.00)
	putexcel I2=`r(p)', nformat(0.00)
	putexcel G3="Likelihood ratio chi2" 
	putexcel H3=`r(chi2_lr)', nformat(0.00)
	putexcel I3=`r(p_lr)', nformat(0.00)
	}	

*---------------------------------------------------------------------------------
	*=========================================================*
	* 	Tables: Differences 15 and 20 in Stage 2 
	*=========================================================*
	** TABLE 3 
	***********
	use `data', clear
	keep if stage==2 
	recode voucher (2=1) (3=2)
	
	* For binary categories 
	foreach var of varlist 	$binaryvar {
	mat drop _all
	
	tab `var' voucher,  matcell(o) 
	scalar a=r(N)
	
	* Create matrices of 1 to calc. adjusted residuals
	mat m1=1\1
	mat m2=1,1
	
	* Calculate the rowsum
	forval i=0/1			{
	ta  `var'  voucher if `var'==`i' 
	mat row_`i'=r(N)
	}
	mat rowall=row_0\row_1
	
	* Calculate the colsum (always 2)
	forval i=1/2			{
		ta  `var'  voucher if voucher==`i'
		mat col_vouch`i'=r(N)
	}
	mat col_vouch=col_vouch1, col_vouch2
	
	* Create matrix for expected observations 
	mat mult=(rowall*col_vouch)
	mat e   = mult/a
	
	* Create d1 and d2
	mat d1=m1-(rowall/a)
	mat d2=m2-(col_vouch/a)
	mat e1=d1*d2
	
	* Multiply each cell in e1 to corresponding cell in expected frequencies matrix 'e'
	tab  `var'  voucher,  matcell(o) 
	matlist o
	return list
	mat adj=J(r(r), r(c), 0)
	mat res=J(r(r), r(c), 0)
	local rw=`r(r)'
	local cl=`r(c)'
	forvalues r = 1/`rw' 		{
		forvalues c = 1/`cl' 	{
		matrix adj[`r',`c']= sqrt(e[`r',`c']*e1[`r',`c'])
		matrix res[`r',`c']= (o[`r',`c']-e[`r',`c'])/adj[`r',`c']
		mat res`r'=res[`r',1], res[`r',2]
	}
	}

	* Take rows out of each observed and expected frequencies 
	tab `var' voucher,  matcell(o) 
	matrix list o
	local rw=`r(r)'
	local cl=`r(c)'
	forvalues r = 1/`rw' 		{
		forvalues c = 1/`cl' 	{
		mat o`r'=o[`r',1], o[`r',2]
		mat e`r'=e[`r',1], e[`r',2]
	}
	}
							
	*Total matrix
	mat all_`var'=o1\e1\res1\o2\e2\res2
	
	* Put into excel
	putexcel clear
	putexcel set IA_Stage2.xlsx, modify sheet("`var'")
	* Labels depending on variable
	putexcel B2="`:label (`var') 0'" B5="`:label (`var') 1'"
	putexcel C2=matrix(all_`var'), nformat(number_d2)
	putexcel C1="£15" D1="£20" 
	putexcel A2="Observed" A3="Expected" A4="Adjusted residuals"
	putexcel A5="Observed" A6="Expected" A7="Adjusted residuals"
	putexcel I2="Pearson's chi2"  J1="Chi-square" K1="p-value"
	tabchi `var' voucher, a
	putexcel J2=`r(chi2)', nformat(0.00)
	putexcel K2=`r(p)', nformat(0.00)
	putexcel I3="Likelihood ratio chi2" 
	putexcel J3=`r(chi2_lr)', nformat(0.00)
	putexcel K3=`r(p_lr)', nformat(0.00)
	}
	
	*=========================================================*
	* For categorical variables starting from "1"
	
	foreach var of varlist $categoricalvar1	 {
	mat drop _all	
	tab `var' voucher,  matcell(o) 
	scalar a=r(N)
	
	* Create matrices of 1 to calc. adjusted residuals
	mat m2=1,1
	* Calculate the rowsum
	tab `var' voucher,  matcell(o) 
	matrix list o
	local rw=`r(r)'
	forval i=1/`rw'	{
	ta  `var'  voucher if `var'==`i' 
	mat row_`i'=r(N)
	}
	// Three categories
		if "`var'"== "edu_uni" | "`var'"== "actstat" | "`var'" == "disability" | "`var'"== "genhealth" | "`var'" == "hhnetincome" | "`var'"=="surv_use" | "`var'"=="surv_diff" | "`var'"=="surv_dur" | "`var'"=="consent_cat"   {
			mat rowall=row_1\row_2\row_3
		}
	// Five categoriess
		else if "`var'" == "ethnic_grp" {
			mat rowall=row_1\row_2\row_3\row_4\row_5
		}
	// Four categories
		else							{
			mat rowall=row_1\row_2\row_3\row_4
		}
	* Calculate the colsum
	forval i=1/2{
		ta  `var'  voucher if voucher==`i'
		mat col_vouch`i'=r(N)
		}
	mat col_vouch=col_vouch1, col_vouch2
	
	* Create matrix for expected observations 
	mat mult=(rowall*col_vouch)
	mat e   = mult/a
	
	* Create d1 and d2
		if "`var'"== "edu_uni" | "`var'"== "actstat" | "`var'" == "disability" | "`var'" == "genhealth" | "`var'" == "hhnetincome" | "`var'"=="surv_use" | "`var'"=="surv_diff" | "`var'"=="surv_dur" | "`var'"=="consent_cat"   {
	mat m11=1\1\1				
	mat d1=m11-(rowall/a)
	}
	else if "`var'" == "ethnic_grp" {
	mat m12=1\1\1\1\1
	mat d1=m12-(rowall/a)
		}	
	else						{
	mat m1=1\1\1\1
	mat d1=m1-(rowall/a)
	}
	mat d2=m2-(col_vouch/a)
	mat e1=d1*d2
	
	* Multiply each cell in e1 to corresponding cell in expected frequencies matrix 'e'
	tab  `var'  voucher,  matcell(o) 
	matlist o
	return list
	mat adj=J(r(r), r(c), 0)
	mat res=J(r(r), r(c), 0)
	local rw=`r(r)'
	local cl=`r(c)'
	forvalues r = 1/`rw' 		{
		forvalues c = 1/`cl' 	{
		matrix adj[`r',`c']= sqrt(e[`r',`c']*e1[`r',`c'])
		matrix res[`r',`c']= (o[`r',`c']-e[`r',`c'])/adj[`r',`c']
		mat res`r'=res[`r',1], res[`r',2]
	}
	}
	* Take rows out of each observed and expected frequencies 
	tab `var' voucher,  matcell(o) 
	matrix list o
	local rw=`r(r)'
	local cl=`r(c)'
	forvalues r = 1/`rw' 		{
		forvalues c = 1/`cl' 	{
		mat o`r'=o[`r',1], o[`r',2]
		mat e`r'=e[`r',1], e[`r',2]
	}
	}
	
	*Total matrix
		if "`var'"== "edu_uni" | "`var'"== "actstat" | "`var'" == "disability" | "`var'" =="genhealth" | "`var'" == "hhnetincome" | "`var'"=="surv_use" | "`var'"=="surv_diff" | "`var'"=="surv_dur" | "`var'"=="consent_cat"  	{
	mat all_`var'=o1\e1\res1\o2\e2\res2\o3\e3\res3	
	}
	else if "`var'" == "ethnic_grp"					{
	 mat all_`var'=o1\e1\res1\o2\e2\res2\o3\e3\res3\o4\e4\res4\o5\e5\res5 
	}
	else						{
	mat all_`var'=o1\e1\res1\o2\e2\res2\o3\e3\res3\o4\e4\res4
	}
	* Put into excel
	putexcel clear
	putexcel set IA_Stage2.xlsx, modify sheet("`var'")
		if "`var'"== "edu_uni" | "`var'"== "actstat" | "`var'" == "disability" | "`var'" == "genhealth" | "`var'" == "hhnetincome" | "`var'"=="surv_use" | "`var'"=="surv_diff" | "`var'"=="surv_dur" | "`var'"=="consent_cat" 	{
		putexcel B2="`:label (`var') 1'" B5="`:label (`var') 2'" B8="`:label (`var') 3'" 
	}
	else if "`var'" == "ethnic_grp"	{
	    putexcel B2="`:label (`var') 1'" B5="`:label (`var') 2'" B8="`:label (`var') 3'" B11="`:label (`var') 4'" B14="`:label (`var') 5'" 
	}
	else		{
		putexcel B2="`:label (`var') 1'" B5="`:label (`var') 2'" B8="`:label (`var') 3'" B11="`:label (`var') 4'"
	}
	putexcel C2=matrix(all_`var'), nformat(number_d2)
	putexcel C1="£15" D1="£20" 
	putexcel A2="Observed" A3="Expected" A4="Adjusted residuals"
	putexcel A5="Observed" A6="Expected" A7="Adjusted residuals"
	putexcel A8="Observed" A9="Expected" A10="Adjusted residuals"
	putexcel A11="Observed" A12="Expected" A13="Adjusted residuals"
	putexcel I2="Pearson's chi2"  J1="Chi-square" K1="p-value"
	tabchi `var' voucher, a
	putexcel J2=`r(chi2)', nformat(0.00)
	putexcel K2=`r(p)', nformat(0.00)
	putexcel I3="Likelihood ratio chi2" 
	putexcel J3=`r(chi2_lr)', nformat(0.00)
	putexcel K3=`r(p_lr)', nformat(0.00)
	}
	
	*=========================================================*
	* For categorical variables starting from "0"
	
	foreach var of varlist numbiochild {
	mat drop _all
	
	tab `var' stage,  matcell(o) 
	scalar a=r(N)
	
	* Create matrices of 1 to calc. adjusted residuals
	mat m1=1\1\1
	mat m2=1,1
	
	* Calculate the rowsum
	tab `var' voucher,  matcell(o) 
	matrix list o
	local rw=`r(r)'
	forval i=0/`rw'	{
	ta  `var'  voucher if `var'==`i' 
	mat row_`i'=r(N)
	}
	mat rowall=row_0\row_1\row_2

	* Calculate the colsum
	forval i=1/2	{
		ta  `var'  voucher if voucher==`i'
		mat col_vouch`i'=r(N)
	}
	mat col_vouch=col_vouch1, col_vouch2
	
	* Create matrix for expected observations 
	mat mult=(rowall*col_vouch)
	mat e   = mult/a
	
	* Create d1 and d2
	mat d1=m1-(rowall/a)
	mat d2=m2-(col_vouch/a)
	mat e1=d1*d2
	
	* Multiply each cell in e1 to corresponding cell in expected frequencies matrix 'e'
	tab  `var'  voucher,  matcell(o) 
	matlist o
	return list
	mat adj=J(r(r), r(c), 0)
	mat res=J(r(r), r(c), 0)
	local rw=`r(r)'
	local cl=`r(c)'
	forvalues r = 1/`rw' 		{
		forvalues c = 1/`cl' 	{
		matrix adj[`r',`c']= sqrt(e[`r',`c']*e1[`r',`c'])
		matrix res[`r',`c']= (o[`r',`c']-e[`r',`c'])/adj[`r',`c']
		mat res`r'=res[`r',1], res[`r',2]
	}
	}
	
	* Take rows out of each observed and expected frequencies 
	tab `var' voucher,  matcell(o) 
	matrix list o
	local rw=`r(r)'
	local cl=`r(c)'
	forvalues r = 1/`rw' 		{
		forvalues c = 1/`cl' 	{
		mat o`r'=o[`r',1], o[`r',2]
		mat e`r'=e[`r',1], e[`r',2]
	}
	}
	
	*Total matrix 
		mat all_`var'=o1\e1\res1\o2\e2\res2\o3\e3\res3

	* Put into excel
	putexcel clear
	putexcel set IA_Stage2.xlsx, modify sheet("`var'")
	if "`var'"=="numbiochild"	{
		putexcel B2="No children" B5="1 child" B8="2 children" B11="3 or more"
	}
	putexcel C2=matrix(all_`var'), nformat(number_d2)
	putexcel C1="£15" D1="£20"   
	putexcel A2="Observed" A3="Expected" A4="Adjusted residuals"
	putexcel A5="Observed" A6="Expected" A7="Adjusted residuals"
	putexcel A8="Observed" A9="Expected" A10="Adjusted residuals"
	putexcel A11="Observed" A12="Expected" A13="Adjusted residuals"
	putexcel I2="Pearson's chi2"  J1="Chi-square" K1="p-value"
	tabchi `var' voucher, a
	putexcel J2=`r(chi2)', nformat(0.00)
	putexcel K2=`r(p)', nformat(0.00)
	putexcel I3="Likelihood ratio chi2" 
	putexcel J3=`r(chi2_lr)', nformat(0.00)
	putexcel K3=`r(p_lr)', nformat(0.00)
	}

*---------------------------------------------------------------------------------
	*=================================================================*
	* 	Tables: Differences between Stage 1 GBP 20 and Stage 2  GBP 20
	*=================================================================*
	** TABLE 4
	***********
	use `data', clear
	* For binary categories 
	foreach var of varlist 	$binaryvar {
	mat drop _all
	
	tab `var' stage_voucher,  matcell(o) 
	scalar a=r(N)
	
	* Create matrices of 1 to calc. adjusted residuals
	mat m1=1\1
	mat m2=1,1
	
	* Calculate the rowsum
	forval i=0/1			{
	ta  `var'  stage_voucher if `var'==`i' 
	mat row_`i'=r(N)
	}
	mat rowall=row_0\row_1
	
	* Calculate the colsum (always 2)
	forval i=1/2			{
		ta  `var'  stage_voucher if stage_voucher==`i'
		mat col_vouch`i'=r(N)
	}
	mat col_vouch=col_vouch1, col_vouch2
	
	* Create matrix for expected observations 
	mat mult=(rowall*col_vouch)
	mat e   = mult/a
	
	* Create d1 and d2
	mat d1=m1-(rowall/a)
	mat d2=m2-(col_vouch/a)
	mat e1=d1*d2
	
	* Multiply each cell in e1 to corresponding cell in expected frequencies matrix 'e'
	tab  `var'  stage_voucher,  matcell(o) 
	matlist o
	return list
	mat adj=J(r(r), r(c), 0)
	mat res=J(r(r), r(c), 0)
	local rw=`r(r)'
	local cl=`r(c)'
	forvalues r = 1/`rw' 		{
		forvalues c = 1/`cl' 	{
		matrix adj[`r',`c']= sqrt(e[`r',`c']*e1[`r',`c'])
		matrix res[`r',`c']= (o[`r',`c']-e[`r',`c'])/adj[`r',`c']
		mat res`r'=res[`r',1], res[`r',2]
	}
	}

	* Take rows out of each observed and expected frequencies 
	tab `var' stage_voucher,  matcell(o) 
	matrix list o
	local rw=`r(r)'
	local cl=`r(c)'
	forvalues r = 1/`rw' 		{
		forvalues c = 1/`cl' 	{
		mat o`r'=o[`r',1], o[`r',2]
		mat e`r'=e[`r',1], e[`r',2]
	}
	}
							
	*Total matrix
	mat all_`var'=o1\e1\res1\o2\e2\res2
	
	* Put into excel
	putexcel clear
	putexcel set IA_stagevoucher.xlsx, modify sheet("`var'")
	* Labels depending on variable
	putexcel B2="`:label (`var') 0'" B5="`:label (`var') 1'"
	putexcel C2=matrix(all_`var'), nformat(number_d2)
	putexcel C1="Stage 1 GBP20" D1="Stage 2 GBP20" 
	putexcel A2="Observed" A3="Expected" A4="Adjusted residuals"
	putexcel A5="Observed" A6="Expected" A7="Adjusted residuals"
	putexcel I2="Pearson's chi2"  J1="Chi-square" K1="p-value"
	tabchi `var' stage, a
	putexcel J2=`r(chi2)', nformat(0.00)
	putexcel K2=`r(p)', nformat(0.00)
	putexcel I3="Likelihood ratio chi2" 
	putexcel J3=`r(chi2_lr)', nformat(0.00)
	putexcel K3=`r(p_lr)', nformat(0.00)
	}
	
					
	*=========================================================*
	* For categorical variables starting from "1"
	
	foreach var of varlist $categoricalvar1	 {
	mat drop _all
	
	tab `var' stage_voucher,  matcell(o) 
	scalar a=r(N)
	
	* Create matrices of 1 to calc. adjusted residuals
	mat m2=1,1
	
	* Calculate the rowsum
	tab `var' stage_voucher,  matcell(o) 
	matrix list o
	local rw=`r(r)'
	forval i=1/`rw'	{
	ta  `var'  stage_voucher if `var'==`i' 
	mat row_`i'=r(N)
	}
	// Three categories
		if "`var'"== "edu_uni" | "`var'"== "actstat"	| "`var'" == "disability" | "`var'" == "genhealth" | "`var'" == "hhnetincome" | "`var'"=="surv_use" | "`var'"=="surv_diff" | "`var'"=="surv_dur" | "`var'"=="consent_cat"   {
			mat rowall=row_1\row_2\row_3
		}
	// Five categoriess
		else if "`var'" == "ethnic_grp" {
			mat rowall=row_1\row_2\row_3\row_4\row_5
		}
	// Four categories
		else							{
			mat rowall=row_1\row_2\row_3\row_4
		}
	* Calculate the colsum
	forval i=1/2{
		ta  `var'  stage_voucher if stage_voucher==`i'
		mat col_vouch`i'=r(N)
		}
	mat col_vouch=col_vouch1, col_vouch2
	
	* Create matrix for expected observations 
	mat mult=(rowall*col_vouch)
	mat e   = mult/a
	
	* Create d1 and d2
		if "`var'"== "edu_uni" | "`var'"== "actstat"	| "`var'" == "disability" | "`var'" == "genhealth" | "`var'" == "hhnetincome" | "`var'"=="surv_use" | "`var'"=="surv_diff" | "`var'"=="surv_dur" | "`var'"=="consent_cat"  {
	mat m11=1\1\1				
	mat d1=m11-(rowall/a)
	}
	else if "`var'" == "ethnic_grp" {
	mat m12=1\1\1\1\1
	mat d1=m12-(rowall/a)
		}	
	else						{
	mat m1=1\1\1\1
	mat d1=m1-(rowall/a)
	}
	mat d2=m2-(col_vouch/a)
	mat e1=d1*d2
	
	* Multiply each cell in e1 to corresponding cell in expected frequencies matrix 'e'
	tab  `var'  stage_voucher,  matcell(o) 
	matlist o
	return list
	mat adj=J(r(r), r(c), 0)
	mat res=J(r(r), r(c), 0)
	local rw=`r(r)'
	local cl=`r(c)'
	forvalues r = 1/`rw' 		{
		forvalues c = 1/`cl' 	{
		matrix adj[`r',`c']= sqrt(e[`r',`c']*e1[`r',`c'])
		matrix res[`r',`c']= (o[`r',`c']-e[`r',`c'])/adj[`r',`c']
		mat res`r'=res[`r',1], res[`r',2]
	}
	}
	
	* Take rows out of each observed and expected frequencies 
	tab `var' stage_voucher,  matcell(o) 
	matrix list o
	local rw=`r(r)'
	local cl=`r(c)'
	forvalues r = 1/`rw' 		{
		forvalues c = 1/`cl' 	{
		mat o`r'=o[`r',1], o[`r',2]
		mat e`r'=e[`r',1], e[`r',2]
	}
	}
	
	*Total matrix
		if "`var'"== "edu_uni" | "`var'"== "actstat"	| "`var'" == "disability" | "`var'" == "genhealth" | "`var'" == "hhnetincome" | "`var'"=="surv_use" | "`var'"=="surv_diff" | "`var'"=="surv_dur" | "`var'"=="consent_cat"  	{
	mat all_`var'=o1\e1\res1\o2\e2\res2\o3\e3\res3	
	}
	else if "`var'" == "ethnic_grp"					{
	 mat all_`var'=o1\e1\res1\o2\e2\res2\o3\e3\res3\o4\e4\res4\o5\e5\res5 
	}
	else						{
	mat all_`var'=o1\e1\res1\o2\e2\res2\o3\e3\res3\o4\e4\res4
	}
	* Put into excel
	putexcel clear
	putexcel set IA_stagevoucher.xlsx, modify sheet("`var'")
		if "`var'"== "edu_uni" | "`var'"== "actstat" | "`var'" == "disability" | "`var'" == "genhealth" | "`var'" == "hhnetincome" | "`var'"=="surv_use" | "`var'"=="surv_diff" | "`var'"=="surv_dur" | "`var'"=="consent_cat" 	{
		putexcel B2="`:label (`var') 1'" B5="`:label (`var') 2'" B8="`:label (`var') 3'" 
	}
	else if "`var'" == "ethnic_grp"	{
	    putexcel B2="`:label (`var') 1'" B5="`:label (`var') 2'" B8="`:label (`var') 3'" B11="`:label (`var') 4'" B14="`:label (`var') 5'" 
	}
	else		{
		putexcel B2="`:label (`var') 1'" B5="`:label (`var') 2'" B8="`:label (`var') 3'" B11="`:label (`var') 4'"
	}
	putexcel C2=matrix(all_`var'), nformat(number_d2)
	putexcel C1="Stage 1 GBP20" D1="Stage 2 GBP20"  
	putexcel A2="Observed" A3="Expected" A4="Adjusted residuals"
	putexcel A5="Observed" A6="Expected" A7="Adjusted residuals"
	putexcel A8="Observed" A9="Expected" A10="Adjusted residuals"
	putexcel A11="Observed" A12="Expected" A13="Adjusted residuals"
	putexcel I2="Pearson's chi2"  J1="Chi-square" K1="p-value"
	tabchi `var' stage_voucher, a
	putexcel J2=`r(chi2)', nformat(0.00)
	putexcel K2=`r(p)', nformat(0.00)
	putexcel I3="Likelihood ratio chi2" 
	putexcel J3=`r(chi2_lr)', nformat(0.00)
	putexcel K3=`r(p_lr)', nformat(0.00)
	}
	
	*=========================================================*
	* For categorical variables starting from "0"
	
	foreach var of varlist numbiochild {
	mat drop _all
	
	tab `var' stage_voucher,  matcell(o) 
	scalar a=r(N)
	
	* Create matrices of 1 to calc. adjusted residuals
	mat m1=1\1\1
	mat m2=1,1
	
	* Calculate the rowsum
	tab `var' stage_voucher,  matcell(o) 
	matrix list o
	local rw=`r(r)'
	forval i=0/`rw'	{
	ta  `var'  stage_voucher if `var'==`i' 
	mat row_`i'=r(N)
	}
	mat rowall=row_0\row_1\row_2

	* Calculate the colsum
	forval i=1/2	{
		ta  `var'  stage_voucher if stage_voucher==`i'
		mat col_vouch`i'=r(N)
	}
	mat col_vouch=col_vouch1, col_vouch2
	
	* Create matrix for expected observations 
	mat mult=(rowall*col_vouch)
	mat e   = mult/a
	
	* Create d1 and d2
	mat d1=m1-(rowall/a)
	mat d2=m2-(col_vouch/a)
	mat e1=d1*d2
	
	* Multiply each cell in e1 to corresponding cell in expected frequencies matrix 'e'
	tab  `var'  stage_voucher,  matcell(o) 
	matlist o
	return list
	mat adj=J(r(r), r(c), 0)
	mat res=J(r(r), r(c), 0)
	local rw=`r(r)'
	local cl=`r(c)'
	forvalues r = 1/`rw' 		{
		forvalues c = 1/`cl' 	{
		matrix adj[`r',`c']= sqrt(e[`r',`c']*e1[`r',`c'])
		matrix res[`r',`c']= (o[`r',`c']-e[`r',`c'])/adj[`r',`c']
		mat res`r'=res[`r',1], res[`r',2]
	}
	}
	
	* Take rows out of each observed and expected frequencies 
	tab `var' stage_voucher,  matcell(o) 
	matrix list o
	local rw=`r(r)'
	local cl=`r(c)'
	forvalues r = 1/`rw' 		{
		forvalues c = 1/`cl' 	{
		mat o`r'=o[`r',1], o[`r',2]
		mat e`r'=e[`r',1], e[`r',2]
	}
	}
	
	*Total matrix 
		mat all_`var'=o1\e1\res1\o2\e2\res2\o3\e3\res3

	* Put into excel
	putexcel clear
	putexcel set IA_stagevoucher.xlsx, modify sheet("`var'")
	if "`var'"=="numbiochild"	{
		putexcel B2="No children" B5="1 child" B8="2 children" B11="3 or more"
	}
	putexcel C2=matrix(all_`var'), nformat(number_d2)
	putexcel C1="Stage 1 GBP20" D1="Stage 2 GBP20"  
	putexcel A2="Observed" A3="Expected" A4="Adjusted residuals"
	putexcel A5="Observed" A6="Expected" A7="Adjusted residuals"
	putexcel A8="Observed" A9="Expected" A10="Adjusted residuals"
	putexcel A11="Observed" A12="Expected" A13="Adjusted residuals"
	putexcel I2="Pearson's chi2"  J1="Chi-square" K1="p-value"
	tabchi `var' stage_voucher, a
	putexcel J2=`r(chi2)', nformat(0.00)
	putexcel K2=`r(p)', nformat(0.00)
	putexcel I3="Likelihood ratio chi2" 
	putexcel J3=`r(chi2_lr)', nformat(0.00)
	putexcel K3=`r(p_lr)', nformat(0.00)
	}
	
*---------------------------------------------------------------------------------
	*=========================================================*
	* 	Tables: Differences between Stage 1 and Stage 2 
	*=========================================================*
	** TABLE 5
	***********
	use `data', clear
	* For binary categories 
	foreach var of varlist 	$binaryvar {
	mat drop _all
	
	tab `var' stage,  matcell(o) 
	scalar a=r(N)
	
	* Create matrices of 1 to calc. adjusted residuals
	mat m1=1\1
	mat m2=1,1
	
	* Calculate the rowsum
	forval i=0/1			{
	ta  `var'  stage if `var'==`i' 
	mat row_`i'=r(N)
	}
	mat rowall=row_0\row_1
	
	* Calculate the colsum (always 2)
	forval i=1/2			{
		ta  `var'  stage if stage==`i'
		mat col_vouch`i'=r(N)
	}
	mat col_vouch=col_vouch1, col_vouch2
	
	* Create matrix for expected observations 
	mat mult=(rowall*col_vouch)
	mat e   = mult/a
	
	* Create d1 and d2
	mat d1=m1-(rowall/a)
	mat d2=m2-(col_vouch/a)
	mat e1=d1*d2
	
	* Multiply each cell in e1 to corresponding cell in expected frequencies matrix 'e'
	tab  `var'  stage,  matcell(o) 
	matlist o
	return list
	mat adj=J(r(r), r(c), 0)
	mat res=J(r(r), r(c), 0)
	local rw=`r(r)'
	local cl=`r(c)'
	forvalues r = 1/`rw' 		{
		forvalues c = 1/`cl' 	{
		matrix adj[`r',`c']= sqrt(e[`r',`c']*e1[`r',`c'])
		matrix res[`r',`c']= (o[`r',`c']-e[`r',`c'])/adj[`r',`c']
		mat res`r'=res[`r',1], res[`r',2]
	}
	}

	* Take rows out of each observed and expected frequencies 
	tab `var' stage,  matcell(o) 
	matrix list o
	local rw=`r(r)'
	local cl=`r(c)'
	forvalues r = 1/`rw' 		{
		forvalues c = 1/`cl' 	{
		mat o`r'=o[`r',1], o[`r',2]
		mat e`r'=e[`r',1], e[`r',2]
	}
	}
							
	*Total matrix
	mat all_`var'=o1\e1\res1\o2\e2\res2
	
	* Put into excel
	putexcel clear
	putexcel set IA_bystages.xlsx, modify sheet("`var'")
	* Labels depending on variable
	putexcel B2="`:label (`var') 0'" B5="`:label (`var') 1'"
	putexcel C2=matrix(all_`var'), nformat(number_d2)
	putexcel C1="Stage 1" D1="Stage 2" 
	putexcel A2="Observed" A3="Expected" A4="Adjusted residuals"
	putexcel A5="Observed" A6="Expected" A7="Adjusted residuals"
	putexcel I2="Pearson's chi2"  J1="Chi-square" K1="p-value"
	tabchi `var' stage, a
	putexcel J2=`r(chi2)', nformat(0.00)
	putexcel K2=`r(p)', nformat(0.00)
	putexcel I3="Likelihood ratio chi2" 
	putexcel J3=`r(chi2_lr)', nformat(0.00)
	putexcel K3=`r(p_lr)', nformat(0.00)
	}
	
							
	*=========================================================*
	* For categorical variables starting from "1"
	
	foreach var of varlist $categoricalvar1	 {
	mat drop _all
	
	tab `var' stage,  matcell(o) 
	scalar a=r(N)
	
	* Create matrices of 1 to calc. adjusted residuals
	mat m2=1,1
	
	* Calculate the rowsum
	tab `var' stage,  matcell(o) 
	matrix list o
	local rw=`r(r)'
	forval i=1/`rw'	{
	ta  `var'  stage if `var'==`i' 
	mat row_`i'=r(N)
	}
	// Three categories
		if "`var'"== "edu_uni" | "`var'"== "actstat"	| "`var'" == "disability" | "`var'" == "genhealth" | "`var'" == "hhnetincome" | "`var'"=="surv_use" | "`var'"=="surv_diff" | "`var'"=="surv_dur" | "`var'"=="consent_cat"   {
			mat rowall=row_1\row_2\row_3
		}
	// Five categoriess
		else if "`var'" == "ethnic_grp" {
			mat rowall=row_1\row_2\row_3\row_4\row_5
		}
	// Four categories
		else							{
			mat rowall=row_1\row_2\row_3\row_4
		}
	* Calculate the colsum
	forval i=1/2{
		ta  `var'  stage if stage==`i'
		mat col_vouch`i'=r(N)
		}
	mat col_vouch=col_vouch1, col_vouch2
	
	* Create matrix for expected observations 
	mat mult=(rowall*col_vouch)
	mat e   = mult/a
	
	* Create d1 and d2
		if "`var'"== "edu_uni" | "`var'"== "actstat"	| "`var'" == "disability" | "`var'" == "genhealth" | "`var'" == "hhnetincome" | "`var'"=="surv_use" | "`var'"=="surv_diff" | "`var'"=="surv_dur" | "`var'"=="consent_cat"  {
	mat m11=1\1\1				
	mat d1=m11-(rowall/a)
	}
	else if "`var'" == "ethnic_grp" {
	mat m12=1\1\1\1\1
	mat d1=m12-(rowall/a)
		}	
	else						{
	mat m1=1\1\1\1
	mat d1=m1-(rowall/a)
	}
	mat d2=m2-(col_vouch/a)
	mat e1=d1*d2
	
	* Multiply each cell in e1 to corresponding cell in expected frequencies matrix 'e'
	tab  `var'  stage,  matcell(o) 
	matlist o
	return list
	mat adj=J(r(r), r(c), 0)
	mat res=J(r(r), r(c), 0)
	local rw=`r(r)'
	local cl=`r(c)'
	forvalues r = 1/`rw' 		{
		forvalues c = 1/`cl' 	{
		matrix adj[`r',`c']= sqrt(e[`r',`c']*e1[`r',`c'])
		matrix res[`r',`c']= (o[`r',`c']-e[`r',`c'])/adj[`r',`c']
		mat res`r'=res[`r',1], res[`r',2]
	}
	}
	
	* Take rows out of each observed and expected frequencies 
	tab `var' stage,  matcell(o) 
	matrix list o
	local rw=`r(r)'
	local cl=`r(c)'
	forvalues r = 1/`rw' 		{
		forvalues c = 1/`cl' 	{
		mat o`r'=o[`r',1], o[`r',2]
		mat e`r'=e[`r',1], e[`r',2]
	}
	}
	
	*Total matrix
		if "`var'"== "edu_uni" | "`var'"== "actstat"	| "`var'" == "disability" | "`var'" == "genhealth" | "`var'" == "hhnetincome" | "`var'"=="surv_use" | "`var'"=="surv_diff" | "`var'"=="surv_dur" | "`var'"=="consent_cat"  {
	mat all_`var'=o1\e1\res1\o2\e2\res2\o3\e3\res3	
	}
	else if "`var'" == "ethnic_grp"					{
	 mat all_`var'=o1\e1\res1\o2\e2\res2\o3\e3\res3\o4\e4\res4\o5\e5\res5 
	}
	else						{
	mat all_`var'=o1\e1\res1\o2\e2\res2\o3\e3\res3\o4\e4\res4
	}
	* Put into excel
	putexcel clear
	putexcel set IA_bystages.xlsx, modify sheet("`var'")
		if "`var'"== "edu_uni" | "`var'"== "actstat"	| "`var'" == "disability" | "`var'" == "genhealth" | "`var'" == "hhnetincome" | "`var'"=="surv_use" | "`var'"=="surv_diff" | "`var'"=="surv_dur" | "`var'"=="consent_cat" 	{
		putexcel B2="`:label (`var') 1'" B5="`:label (`var') 2'" B8="`:label (`var') 3'" 
	}
	else if "`var'" == "ethnic_grp"	{
	    putexcel B2="`:label (`var') 1'" B5="`:label (`var') 2'" B8="`:label (`var') 3'" B11="`:label (`var') 4'" B14="`:label (`var') 5'" 
	}
	else		{
		putexcel B2="`:label (`var') 1'" B5="`:label (`var') 2'" B8="`:label (`var') 3'" B11="`:label (`var') 4'"
	}
	putexcel C2=matrix(all_`var'), nformat(number_d2)
	putexcel C1="Stage 1" D1="Stage 2"  
	putexcel A2="Observed" A3="Expected" A4="Adjusted residuals"
	putexcel A5="Observed" A6="Expected" A7="Adjusted residuals"
	putexcel A8="Observed" A9="Expected" A10="Adjusted residuals"
	putexcel A11="Observed" A12="Expected" A13="Adjusted residuals"
	putexcel I2="Pearson's chi2"  J1="Chi-square" K1="p-value"
	tabchi `var' stage, a
	putexcel J2=`r(chi2)', nformat(0.00)
	putexcel K2=`r(p)', nformat(0.00)
	putexcel I3="Likelihood ratio chi2" 
	putexcel J3=`r(chi2_lr)', nformat(0.00)
	putexcel K3=`r(p_lr)', nformat(0.00)
	}
	
	*=========================================================*
	* For categorical variables starting from "0"
	
	foreach var of varlist numbiochild {
	mat drop _all
	
	tab `var' stage,  matcell(o) 
	scalar a=r(N)
	
	* Create matrices of 1 to calc. adjusted residuals
	mat m1=1\1\1
	mat m2=1,1
	
	* Calculate the rowsum
	tab `var' stage,  matcell(o) 
	matrix list o
	local rw=`r(r)'
	forval i=0/`rw'	{
	ta  `var'  stage if `var'==`i' 
	mat row_`i'=r(N)
	}
	mat rowall=row_0\row_1\row_2

	* Calculate the colsum
	forval i=1/2	{
		ta  `var'  stage if stage==`i'
		mat col_vouch`i'=r(N)
	}
	mat col_vouch=col_vouch1, col_vouch2
	
	* Create matrix for expected observations 
	mat mult=(rowall*col_vouch)
	mat e   = mult/a
	
	* Create d1 and d2
	mat d1=m1-(rowall/a)
	mat d2=m2-(col_vouch/a)
	mat e1=d1*d2
	
	* Multiply each cell in e1 to corresponding cell in expected frequencies matrix 'e'
	tab  `var'  stage,  matcell(o) 
	matlist o
	return list
	mat adj=J(r(r), r(c), 0)
	mat res=J(r(r), r(c), 0)
	local rw=`r(r)'
	local cl=`r(c)'
	forvalues r = 1/`rw' 		{
		forvalues c = 1/`cl' 	{
		matrix adj[`r',`c']= sqrt(e[`r',`c']*e1[`r',`c'])
		matrix res[`r',`c']= (o[`r',`c']-e[`r',`c'])/adj[`r',`c']
		mat res`r'=res[`r',1], res[`r',2]
	}
	}
	
	* Take rows out of each observed and expected frequencies 
	tab `var' stage,  matcell(o) 
	matrix list o
	local rw=`r(r)'
	local cl=`r(c)'
	forvalues r = 1/`rw' 		{
		forvalues c = 1/`cl' 	{
		mat o`r'=o[`r',1], o[`r',2]
		mat e`r'=e[`r',1], e[`r',2]
	}
	}
	
	*Total matrix 
		mat all_`var'=o1\e1\res1\o2\e2\res2\o3\e3\res3

	* Put into excel
	putexcel clear
	putexcel set IA_bystages.xlsx, modify sheet("`var'")
	if "`var'"=="numbiochild"	{
		putexcel B2="No children" B5="1 child" B8="2 children" B11="3 or more"
	}
	putexcel C2=matrix(all_`var'), nformat(number_d2)
	putexcel C1="Stage 1" D1="Stage 2"  
	putexcel A2="Observed" A3="Expected" 	A4="Adjusted residuals"
	putexcel A5="Observed" A6="Expected" 	A7="Adjusted residuals"
	putexcel A8="Observed" A9="Expected" 	A10="Adjusted residuals"
	putexcel A11="Observed" A12="Expected" 	A13="Adjusted residuals"
	putexcel I2="Pearson's chi2"  J1="Chi-square" K1="p-value"
	tabchi `var' stage, a
	putexcel J2=`r(chi2)', nformat(0.00)
	putexcel K2=`r(p)', nformat(0.00)
	putexcel I3="Likelihood ratio chi2" 
	putexcel J3=`r(chi2_lr)', nformat(0.00)
	putexcel K3=`r(p_lr)', nformat(0.00)
	}
	
	
