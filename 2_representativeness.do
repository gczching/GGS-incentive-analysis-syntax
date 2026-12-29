/*------------------------------------------------------------------------------
Author	: Grace Chang
Syntax description: 
- Checking representativeness of Stage 1 vs Stage 2 vs benchmark
- To see if Stage 2 looks "more representative" because of the targeted incentive
------------------------------------------------------------------------------*/
	
* Directories
	global root2 	"~\OneDrive - University of Southampton\Survey\Data\"
	global syntax	"~\OneDrive - University of Southampton\Project_Incentive_Analysis\statafile\temp\master_derived\"
	global apsroot	"~\OneDrive - University of Southampton\Project_representativeness\APS\2022"

	use "$root2\\P17181-GGS-Internal-240222", clear
	cd "~\OneDrive - University of Southampton\Project_Incentive_Analysis\statafile\temp\"

	use "~\OneDrive - University of Southampton\Project_Surveylength\statafile\temp\ggs_internal_clean", clear
	keep if NCOutCome==110
	
* Types of incentives and stages
	g voucher_s2=1 			if Stage=="2" & voucher==2
	replace voucher_s2=2	if Stage=="2" & voucher==3
	label define voucher_s2 1"Stage 2, GBP15" 2"Stage 2, GBP20"
	label values voucher_s2 voucher_s2 
	
	encode Stage, gen(stage)

	* Self-employed/Employee
	g selfemp=1			if DEM06==3
	replace selfemp=0	if DEM06==1 | DEM06==2 | (DEM06>=4 & DEM06<=12)
	label var selfemp "Self-employed"
	label define selfemp_L 0"Not self-employed" 1"Self-employed"
	label values selfemp selfemp_L 
	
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
	
	ta genhealth, gen(ghealth)
	
	*drop edu_uni 
	/* RECATEGORISE EDU-UNI 
	g edu_uni=1			if DEM07>=6 & DEM07<=8
	replace edu_uni=2	if DEM07==4303 | DEM07==4304
	replace edu_uni=3 	if DEM07>=4301 & DEM07<=4302
	label define edu_uni_L 1"Bachelor's equivalent or higher" 2"Secondary up to age 16/further post-16 education" 3"Some secondary or below", replace
	label values edu_uni edu_uni_L	
	*/
	
*------------------------------------------------------------
	* Relabelling variables 
	foreach var in 	sex bornUK white ///
					married selfemp  ///
					ages homeown actstat edu_uni edu_isced loneparent region ///
					ethnic_grp hhsizegroup numbiochild disability ///
					hhnetincome ///
					surv_use surv_diff surv_dur ///
					numbiolgrp {
	sum `var'
	forvalues i=`r(min)'/`r(max)' {
	gen `var'`i'=1 if `var'==`i'
	replace `var'`i'=0 if `var'!=`i'
	replace `var'`i'=. if `var'==.
	label var `var'`i' `"`:label (`var') `i''"' 
	}
	}	
		
	tempfile data
	save `data', replace

*================== Characteristics of sample by stages =================

	global varilist 	sex1 sex0  ///
						ages1 ages2 ages3 ages4  ///
						edu_isced1 edu_isced2 edu_isced3 ///
						edu_uni1 edu_uni2 edu_uni3 ///
						selfemp1 selfemp0 ///
						bornUK1 bornUK0 ///
						married1 married0 ///
						actstat1 actstat2 actstat3 ///
						white1 white0 ///
						ethnic_grp1 ethnic_grp2 ethnic_grp3 ethnic_grp4 ethnic_grp5 ///
						homeown1 homeown2 homeown3 ///
						haspartner haschildren loneparent loneparent0 consent diff_endsmeet ///
						disability1 disability2 disability3 ///
						ghealth1 ghealth2 ghealth3 ///
						hhnetincome1 hhnetincome2 hhnetincome3 ///
						surv_use1 surv_use2 surv_use3 ///
						surv_diff1 surv_diff2 surv_diff3 ///
						surv_dur1 surv_dur2 surv_dur3  ///
						hhsizegroup1 hhsizegroup2 hhsizegroup3 hhsizegroup4 ///
						numbiolgrp0 numbiolgrp1 numbiolgrp2 numbiolgrp3 ///
						region1 region2 region3 region4 region5 region6 ///
						region7 region8 region9 region10 region11 region12			
	
	* FULL SAMPLE 
	use `data', clear
	putexcel set reptable_bystage.xlsx, modify sheet("FULLSAMPLE_edit")
	* Setting up putexcel
	local row=1
	putexcel B1="Unweighted %"
	putexcel C1="LB"
	putexcel D1="UB"
	putexcel E1="Total Obs"
	
	tempvar letter 
	gen `letter' = 65 
	local locletter = char(`letter')
	local locletterb = char(`letter' + 1)
	local locletterc = char(`letter' + 2)
	local locletterd = char(`letter' + 3)
	local loclettere = char(`letter' + 4)
	
	tempvar start
	gen `start' = `row'
	
	foreach var in $varilist	{
	replace `start'=`start'+1 
	levelsof `start', local(levels)
	local a : variable label `var' 
	putexcel `locletter'`levels'="`a'"
	ci prop `var'	
	putexcel `locletterb'`levels'=`r(proportion)'*100, nformat(0.00)
	putexcel `locletterc'`levels'=`r(lb)'*100, nformat(0.00)
	putexcel `locletterd'`levels'=`r(ub)'*100, nformat(0.00)
	ta `var' if `var'==1
	putexcel `loclettere'`levels'=`r(N)',nformat(0)
	}
	
	
	forval i=1/2	{
	use `data', clear
	putexcel set reptable_bystage.xlsx, modify sheet("Stage `i'")
	keep if stage==`i'
	
	* Setting up putexcel
	local row=1
	putexcel B1="Unweighted %"
	putexcel C1="LB"
	putexcel D1="UB"
	putexcel E1="Total Obs"
	
	tempvar letter 
	gen `letter' = 65 
	local locletter = char(`letter')
	local locletterb = char(`letter' + 1)
	local locletterc = char(`letter' + 2)
	local locletterd = char(`letter' + 3)
	local loclettere = char(`letter' + 4)
	
	tempvar start
	gen `start' = `row'
	
	* Proportions and CI
	foreach var in $varilist	{
replace `start'=`start'+1 
levelsof `start', local(levels)
local a : variable label `var' 
putexcel `locletter'`levels'="`a'"
ci prop `var'	
putexcel `locletterb'`levels'=`r(proportion)'*100, nformat(0.00)
putexcel `locletterc'`levels'=`r(lb)'*100, nformat(0.00)
putexcel `locletterd'`levels'=`r(ub)'*100, nformat(0.00)
ta `var' if `var'==1
putexcel `loclettere'`levels'=`r(N)',nformat(0)
	}
	}

*================== Characteristics of sample by stages =================
	
	forval i=1/2	{
	use `data', clear
	putexcel set reptable_bystage.xlsx, modify sheet("Stage`i'_edit")
	keep if stage==`i'
	
	* Setting up putexcel
	local row=1
	putexcel B1="Unweighted %"
	putexcel C1="LB"
	putexcel D1="UB"
	putexcel E1="Total Obs"
	
	tempvar letter 
	gen `letter' = 65 
	local locletter = char(`letter')
	local locletterb = char(`letter' + 1)
	local locletterc = char(`letter' + 2)
	local locletterd = char(`letter' + 3)
	local loclettere = char(`letter' + 4)
	
	tempvar start
	gen `start' = `row'
	
	* Proportions and CI
	foreach var in $varilist	{
replace `start'=`start'+1 
levelsof `start', local(levels)
local a : variable label `var' 
putexcel `locletter'`levels'="`a'"
ci prop `var'	
putexcel `locletterb'`levels'=`r(proportion)'*100, nformat(0.00)
putexcel `locletterc'`levels'=`r(lb)'*100, nformat(0.00)
putexcel `locletterd'`levels'=`r(ub)'*100, nformat(0.00)
ta `var' if `var'==1
putexcel `loclettere'`levels'=`r(N)',nformat(0)
	}
	}	
	
	xxxx
*================== Characteristics of sample by voucher type within stages =================

	forval i=1/3	{
	use `data', clear
	putexcel set reptable_bystage.xlsx, modify sheet("Stage1 voucher`i'")
	keep if stage==1 & voucher==`i'
	
	* Setting up putexcel
	local row=1
	putexcel B1="Unweighted %"
	putexcel C1="LB"
	putexcel D1="UB"
	putexcel E1="Total Obs"
	
	tempvar letter 
	gen `letter' = 65 
	local locletter = char(`letter')
	local locletterb = char(`letter' + 1)
	local locletterc = char(`letter' + 2)
	local locletterd = char(`letter' + 3)
	local loclettere = char(`letter' + 4)
	
	tempvar start
	gen `start' = `row'
	
	* Proportions and CI
	foreach var in $varilist	{
replace `start'=`start'+1 
levelsof `start', local(levels)
local a : variable label `var' 
putexcel `locletter'`levels'="`a'"
ci prop `var'	
putexcel `locletterb'`levels'=`r(proportion)'*100, nformat(0.00)
putexcel `locletterc'`levels'=`r(lb)'*100, nformat(0.00)
putexcel `locletterd'`levels'=`r(ub)'*100, nformat(0.00)
ta `var' if `var'==1
putexcel `loclettere'`levels'=`r(N)',nformat(0)
	}
	}

	
	forval i=2/3	{
	use `data', clear
	putexcel set reptable_bystage.xlsx, modify sheet("Stage2 voucher`i'")
	keep if stage==2 & voucher==`i'
	
	* Setting up putexcel
	local row=1
	putexcel B1="Unweighted %"
	putexcel C1="LB"
	putexcel D1="UB"
	putexcel E1="Total Obs"
	
	tempvar letter 
	gen `letter' = 65 
	local locletter = char(`letter')
	local locletterb = char(`letter' + 1)
	local locletterc = char(`letter' + 2)
	local locletterd = char(`letter' + 3)
	local loclettere = char(`letter' + 4)
	
	tempvar start
	gen `start' = `row'
	
	* Proportions and CI
	foreach var in $varilist	{
replace `start'=`start'+1 
levelsof `start', local(levels)
local a : variable label `var' 
putexcel `locletter'`levels'="`a'"
ci prop `var'	
putexcel `locletterb'`levels'=`r(proportion)'*100, nformat(0.00)
putexcel `locletterc'`levels'=`r(lb)'*100, nformat(0.00)
putexcel `locletterd'`levels'=`r(ub)'*100, nformat(0.00)
ta `var' if `var'==1
putexcel `loclettere'`levels'=`r(N)',nformat(0)
	}
	}

*================== Characteristics of sample by voucher type =================

	forval i=1/2	{
	use `data', clear
	putexcel set reptable_byvoucher.xlsx, modify sheet("I`i'_S2_unweighted")
	keep if voucher_s2==`i'
	
	* Setting up putexcel
	local row=1
	putexcel B1="Unweighted %"
	putexcel C1="LB"
	putexcel D1="UB"
	putexcel E1="Total Obs"
	
	tempvar letter 
	gen `letter' = 65 
	local locletter = char(`letter')
	local locletterb = char(`letter' + 1)
	local locletterc = char(`letter' + 2)
	local locletterd = char(`letter' + 3)
	local loclettere = char(`letter' + 4)
	
	tempvar start
	gen `start' = `row'
	
	* Proportions and CI
	foreach var in $varilist	{
replace `start'=`start'+1 
levelsof `start', local(levels)
local a : variable label `var' 
putexcel `locletter'`levels'="`a'"
ci prop `var'	
putexcel `locletterb'`levels'=`r(proportion)'*100, nformat(0.00)
putexcel `locletterc'`levels'=`r(lb)'*100, nformat(0.00)
putexcel `locletterd'`levels'=`r(ub)'*100, nformat(0.00)
putexcel `loclettere'`levels'=`r(N)',nformat(0)
	}
	}

XXXXXXXXXXXXXXXX

*============ APS data ==========================*
use "$apsroot\apsp_jd22_eul_pwta22.dta", clear
	
	
	keep GB REFWKY ETHUKEUL CTRY9D SEX AGE AAGE HIQUL15D HIQUL22D ///
	TEN1 ETHUKEUL WRKING ILODEFR STATR ///
	LIVTOG MARSTA MARDY6 CRYOX7_EUL_Main PWTA22 INECAC05 GOR9D
	
	keep if AGE>=18 & AGE<=59
	
	global varilist 	sex sex0 white white0 ///
						ethnicity1 ethnicity2 ethnicity3 ethnicity4 ethnicity5 ///
						bornUK bornUK0 ///
						ages1 ages2 ages3 ages4 ///
						agecat1 agecat2 agecat3 agecat4 agecat5 ///
						isced1 isced2 isced3  ///
						educ1 educ2 ///
						married married0 ///
						paidwrk paidwrk0 ///
						act1 act2 act3 ///
						selfemp selfemp0 ///
						ownership1 ownership2 ownership3 ///
						region1 region2 region3 region4 region5 region6 ///
						region7 region8 region9 region10 region11 region12 
						
	* Sex
	g sex=1 if SEX==2
	replace sex=0 if SEX==1
	
	* Region
	ta GOR9D, gen(region)
	label var region1 "North East"
	label var region2 "North West"
	label var region3 "Yorkshire and the Humber"
	label var region4 "East Midlands"
	label var region5 "West Midlands"
	label var region6 "East of England"
	label var region7 "London"
	label var region8 "South East"
	label var region9 "South West"
	label var region10 "Northern Ireland"
	label var region11 "Scotland"
	label var region12 "Wales"
	
	* Tenure
	g tenure=1 			if TEN1==1
	replace tenure=2 	if TEN1>=2 & TEN1<=3
	replace tenure=3	if TEN1>=4 & TEN1<=5
	ta tenure, gen(ownership)
	label var ownership1 "Owned outright"
	label var ownership2 "Mortgate/part rent part mortgage"
	label var ownership3 "Rent/other"

	* Age in categories
	g agecategory=1 		if AGE>=18 & AGE<=24
	replace agecategory=2 	if AGE>=25 & AGE<=34
	replace agecategory=3	if AGE>=35 & AGE<=44
	replace agecategory=4 	if AGE>=45 & AGE<=54
	replace agecategory=5	if AGE>=55 & AGE<=59
	label define agecategory_L 1"18-24" 2"25-34" 3"35-44" 4"45-54" 5"55-59"
	label values agecategory agecategory_L
	label var agecategory "Age in bands"
	
	ta agecategory, gen(agecat)
	label var agecat1 "18-24"
	label var agecat2 "25-34"
	label var agecat3 "35-44"
	label var agecat4 "45-54"
	label var agecat5 "55-59"
	
	g 		ageband=1			if AGE>=18 & AGE<=24
	replace ageband=2			if AGE>=25 & AGE<=34 
	replace ageband=3			if AGE>=35 & AGE<=54
	replace ageband=4			if AGE>=55 & AGE<=59
	
	ta ageband, gen(ages)
	label var ages1 "Age 18 - 24"
	label var ages2 "Age 25 - 34"
	label var ages3 "Age 35 - 54"
	label var ages4 "Age 55 - 59"
	
	* Education 
	g 		edu_uni=1	if HIQUL22D==1 
	replace edu_uni=2	if HIQUL22D>=2 & HIQUL22D<=5
	replace edu_uni=3 	if HIQUL22D==6
	
	ta edu_uni, gen(educ)
	label var educ1 "Degree or equivalent"
	label var educ2 "Other qualification"
	label var educ3 "No qualification"
	
	g 		edu_cat=1	if HIQUL22D==6		
	replace edu_cat=2	if (HIQUL22D>=3 & HIQUL22D<=4) | HIQUL22D==5
	replace edu_cat=3	if HIQUL22D>=1 & HIQUL22D<=2	
	
	ta edu_cat, gen(isced)
	label var isced1 "Low"
	label var isced2 "Medium"
	label var isced3 "High"
	
	* In paid work
	g 		paidwrk=1 	if WRKING==1
	replace paidwrk=0 	if WRKING==2 
	label define paidwrk_L 0"Not in paid work" 1"In paid work"
	label values paidwrk paidwrk_L
	label var paidwrk "In paid work in the last week" 
	//Ignoring Does not apply - seems to be for those employed, unemployed and inactive 
	
	* Activity status 
	g 		actstat=ILODEFR if ILODEFR>0 & ILODEFR<.
	ta actstat, gen(act)
	label var act1 "Employed"
	label var act2 "Unemployed"
	label var act3 "Inactive/Other"
	
	* Self-employed
	g selfemp=1 		if STATR==2
	replace selfemp=0 	if STATR==1 | (STATR>=3 & STATR<=4)
	label define selfemp 1"Self-employed" 0"Not self-employed"
	label values selfemp selfemp
	label var selfemp "Self-employed"
	
	* White ethnicity
	g 		white=1 if ETHUKEUL==1
	replace white=0 if ETHUKEUL>=2 & ETHUKEUL<=9
	label var white "Ethnicity: White"
	
	* Detailed ethnicity
	g ethnic_grp=1 			if ETHUKEUL==1
	replace ethnic_grp=2 	if ETHUKEUL>=3 & ETHUKEUL<=7
	replace ethnic_grp=3	if ETHUKEUL==8
	replace ethnic_grp=4	if ETHUKEUL==2
	replace ethnic_grp=5	if ETHUKEUL==9
	label define ethnic_grp_L 1"White" 2"Asian/Chinese" 3"Black/ African/ Caribbean" 4"Mixed" 5"Arab & Others"
	label values ethnic_grp ethnic_grp_L
	ta ethnic_grp, gen(ethnicity)

	* Born in the UK
	g 		bornUK=1 if CRYOX7_EUL_Main==1
	replace bornUK=0 if CRYOX7_EUL_Main>=2 & CRYOX7_EUL_Main<=5
	label var bornUK "Born in the UK"
	
	* Marcohab
	g married=1 		if MARSTA==2 | MARSTA==3
	replace married=0	if MARSTA==1 | MARSTA>=4 & MARSTA<=5
	label var married "Married"
	
	foreach var of varlist sex white bornUK married paidwrk selfemp {
		g `var'0=1 if `var'==0
		replace `var'0=0 if `var'==1	
	}
	label var sex 			"Female"
	label var sex0 			"Male"
	label var white0 		"Ethnicity: Non-white"
	label var bornUK0		"Not born in the UK"
	label var married0		"Not married"
	label var paidwrk0		"Not in paid work"
	label var selfemp0		"Not self-employed"
	
	putexcel set reptable1.xlsx, modify sheet("APS_ci")
	
	* Setting up putexcel
	local row=1
	putexcel B1="APS 2022 %"
	putexcel C1="LB"
	putexcel D1="UB"
	putexcel E1="Total Obs"
	
	tempvar letter 
	gen `letter' = 65 
	local locletter = char(`letter')
	local locletterb = char(`letter' + 1)
	local locletterc = char(`letter' + 2)
	local locletterd = char(`letter' + 3)
	local loclettere = char(`letter' + 4)
	
	tempvar start
	gen `start' = `row'
	
	* Proportions and CI
	foreach var in $varilist	{
replace `start'=`start'+1 
levelsof `start', local(levels)
local a : variable label `var' 
putexcel `locletter'`levels'="`a'"
ci prop `var' [fw=PWTA22] 	
putexcel `locletterb'`levels'=`r(proportion)', nformat(0.00)
putexcel `locletterc'`levels'=`r(lb)', nformat(0.00)
putexcel `locletterd'`levels'=`r(ub)', nformat(0.00)
putexcel `loclettere'`levels'=`r(N)',nformat(0)
	}	
	
	* Cross-tabs by age
	foreach var of varlist agecat1 agecat2 agecat3 agecat4 agecat5 {
	forval i=0/1	{
	replace `start'=`start'+1 
	levelsof `start', local(levels)
	local a : variable label `var' 
	putexcel `locletter'`levels'="`a'"
	ci prop `var' if sex==`i' [fw=PWTA22] 
	putexcel `locletterb'`levels'=`r(proportion)', nformat(0.00)
	putexcel `locletterc'`levels'=`r(lb)', nformat(0.00)
	putexcel `locletterd'`levels'=`r(ub)', nformat(0.00)
	putexcel `loclettere'`levels'=`r(N)',nformat(0)	
	
	}
	}
	EOF
	