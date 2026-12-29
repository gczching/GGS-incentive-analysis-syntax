*--------------------------------------------------------------------------------
* 	Creating derived variables from main datafile
*--------------------------------------------------------------------------------
	*Set to your current directory 
	local pwd 
	* cd "`pwd'"
	use "UKGGS1_datafile", clear
	
****************** Geographical & demographic variables ************************
	
	* Label Yes-No answers
	label define YesNo 1"Yes" 0"No", replace
	
	* Country
	* Note: I need labels for 2011 Census rural-urban classification: ru11ind
	g ctry2=. if ctry==""
		replace ctry2=1 if ctry=="E92000001"
		replace ctry2=2 if ctry=="N92000002"
		replace ctry2=3 if ctry=="S92000003"
		replace ctry2=4 if ctry=="W92000004"
	label define ctry_L 1"England" 2"Northern Ireland" 3"Scotland" 4"Wales", replace
	label values ctry2 ctry_L 
	label var ctry2 "Country"
	ta ctry2
	
	* Region (3=London)
	encode Region, gen(region)
	ta region
	
	/* NOTE:
	(1) Rest of Scotland – (1) Large Urban Areas, (2) Other Urban Areas, (3) Accessible Small Towns, and (4) Remote Small Towns.
	(2) Rural Scotland – (5) Accessible Rural and (6) Remote Rural Areas.
	*/
	* Locality
	g urbanrural=1 			if ru11ind=="A1"| ru11ind=="B1" | ru11ind=="C1" | ru11ind=="C2"
	replace urbanrural=0 	if ru11ind=="D1" | ru11ind=="D2" | ru11ind=="E1" | ru11ind=="E2" | ru11ind=="F1" | ru11ind=="F2"
	replace urbanrural=1 	if ru11ind=="A" | ru11ind=="B" | ru11ind=="C"
	replace urbanrural=0	if ru11ind=="D" | ru11ind=="E" | ru11ind=="F" | ru11ind=="G" | ru11ind=="H" | ru11ind=="Z9"
	replace urbanrural=1	if ru11ind=="1" | ru11ind=="2" | ru11ind=="3" | ru11ind=="4" | ru11ind=="5"
	replace urbanrural=0	if ru11ind=="6" | ru11ind=="7" | ru11ind=="8"
	label define urbanrural_L 0"Rural" 1"Urban"
	label values urbanrural urbanrural_L
	label var urbanrural "Urban rural locality"
	ta urbanrural
	
* Regrouping categories
	* Sex
	g sex=0 				if DEM01==1 
	replace sex=1 			if DEM01==2
	label define sex_L 0"Male" 1"Female"
	label values sex sex_L 
	label var sex "Sex"
	ta sex
	
	* Born in the UK
	g bornUK=1 				if DEM04a>=4301 & DEM04a<=4304
	replace bornUK=0 		if DEM04a==4305
	label define bornUK_L 0"Not born in the UK" 1"Born in the UK"
	label values bornUK bornUK_L 
	label var bornUK "Country of birth"
	ta bornUK
	
	* Ethnic group
	g white=1 					if Cnt_ATT_4308==1
	replace white=0 			if Cnt_ATT_4308>=2 & Cnt_ATT_4308<=7
	label define white_L 0"Non-White" 1"White"
	label values white white_L 
	label var white "Ethnicity: White"
	ta white 
	
	* 8= Refusal, 9 = DK
	* Ethnic groups harder to classify into 11 groups because NI has different categories 
	
	* Household size
	g hh_size=hhsize 		if hhsize>=1 & hhsize<=3
	replace hh_size=4 		if hhsize>=4 & hhsize<.
	label define hh_size_L 1"1" 2"2" 3"3" 4"4+" 
	label values hh_size hh_size_L 
	label var hh_size "Household size"
	ta hh_size 
	
	* Home ownership
	g 		homeown=1 if  DEM11==4301 
	replace homeown=2 if  DEM11==4302
	replace homeown=3 if  DEM11==4303 | DEM11==4304 | DEM11==3 | DEM11==4 
	label var homeown "Owns home/has mortgage"
	label define homeown_L 1"Owned outright" 2"Mortgage" 3"Rent/other"
	label values homeown homeown_L 
	ta homeown

	*------------------------------------
	* Age in categories
	g agecategory=1 		if age>=18 & age<30
	replace agecategory=2 	if age>=30 & age<40
	replace agecategory=3	if age>=40 & age<50
	replace agecategory=4 	if age>=50 & age<=59
	label define agecategory_L 1"18-29" 2"30-39" 3"40-49" 4"50-59"
	label values agecategory agecategory_L
	label var agecategory "Age in bands"
	ta agecategory
	
	* Education
	g edu_uni=1			if DEM07>=6 & DEM07<=8
	replace edu_uni=0 	if DEM07>=4301 & DEM07<=4304
	label define edu_uni_L 0"Below a degree" 1"Bachelor's equivalent or higher"
	label values edu_uni edu_uni_L
	label var edu_uni "Educated up to a degree"

	g edu_isced=1		if DEM07>=4301 & DEM07<=4303
	replace edu_isced=2	if DEM07==4304
	replace edu_isced=3	if DEM07>=6 & DEM07<=8
	label define edu_isced_L 1"Low" 2"Medium" 3"High"
	label values edu_isced edu_isced_L
	label var edu_isced "ISCED Education level"
	
	* In paid work
	g paidwrk=1 		if WRK02==1
	replace paidwrk=0 	if WRK02==2 | WRK02==3
	label define paidwrk_L 0"Not in paid work" 1"In paid work"
	label values paidwrk paidwrk_L
	label var paidwrk "In paid work in the last week"
	
	* BREXIT
	g BREXIT=Cnt_ATT_4307 if Cnt_ATT_4307>0
	
	* IMD deciles
	gen 	IMDdecile=EIMD2019_decile if ctry2==1
	replace IMDdecile=NIMD2017_decile if ctry2==2
	replace IMDdecile=simd2020_decile if ctry2==3
	replace IMDdecile=WIMD2019_Decile if ctry2==4
		ta IMDdecile
		label var 		IMDdecile "IMD deciles, by country"
		label define 	IMDdecile_L 1"10% most deprived" 10"10% least deprived", replace
		label values 	IMDdecile IMDdecile_L
	
	* IMD 10% and 20% categories
	label define IMD10_L 0"90% less deprived" 1"IMD 10% most deprived"
	label define IMD20_L 0"80% less deprived" 1"IMD 20% most deprived"
	forval i=1/2	{
	g 		IMD`i'0=1 if IMDdecile>0   & IMDdecile<=`i'
	replace IMD`i'0=0 if IMDdecile>`i' & IMDdecile<=10
	label values IMD`i'0 IMD`i'0_L
	label var IMD`i'0 "IMD `i'0% most deprived v.s. the rest"
	}
	
****************** Children and partnerships ******************

	*------------------------------------------
	do "$syntax\NumberChildren- NIDI GC edit.do"
	*------------------------------------------
	
	* Total number of children (categorical)
	g totchildren=0 			if totalchildren==0 
	replace totchildren=1 		if totalchildren==1
	replace totchildren=2 		if totalchildren>=2 & totalchildren<98 
	label define totchildren_L 0"None" 2"2 or more"
	label values totchildren totchildren_L
	label var totchildren "Total number of children"
	ta totchildren
	
	* Has children 
	g haschildren=0			if totalchildren==0
	replace haschildren=1 if totalchildren>=1 & totalchildren<98
	label values haschildren YesNo
	label var haschildren "Has children"
	
	* Number of biological children (categorical)
	* 98=DK (n=45)
	g numbiochild=0 			if numbiol==0 
	replace numbiochild=1 		if numbiol==1
	replace numbiochild=2 		if numbiol>=2 & numbiol<98 
	label define numbiochild_L 0"None" 2"2 or more"
	label values numbiochild numbiochild_L
	label var numbiochild "Number of biological children"
	
	* Current partnerships
	* Respondent has a partner
	recode haspartner (-1=.) (2=0)
	
	* Respondent is living with partner
	g livingpartner=1				if DEM30a==1
	replace livingpartner=0 		if DEM30a==2
	label values livingpartner YesNo
	label var livingpartner "Respondent is living with partner"
	
	* Partnership and living arrangements
	g partnerliving=1			if haspartner==0 
	replace partnerliving=2		if haspartner==1 & livingpartner==1
	replace partnerliving=3   	if haspartner==1 & livingpartner==0
	label define partnerliving_L 1"Has no partner" 2"Has a partner & living together" 3"Has a partner but not living together", replace
	label values partnerliving partnerliving_L
	label var partnerliving "Partnership and living arrangements"
	ta partnerliving
	
	* Lone partner = has a partner but not living together, or no partner & have children
	g loneparent=1			if partnerliving==3 & haschildren==1
	replace loneparent=1	if partnerliving==1 & haschildren==1
	replace loneparent=0	if partnerliving==1 & haschildren==0
	replace loneparent=0	if partnerliving==2 //regardless of children or not, in couple living together
	replace loneparent=0 	if partnerliving==3 & haschildren==0
	ta loneparent
	label define loneparent_L 0"Not lone parent" 1"Lone parent"
	label values loneparent loneparent_L
	label var loneparent "Whether lone parent: no partner or living away from partner & have children"
	ta loneparent 
	
	* Lone mother
	g lonemother=1			if loneparent==1 & sex==1
	replace lonemother=0	if loneparent==1 & sex==0
	replace lonemother=0	if loneparent==0
	label var lonemother 		"Lone mother"
	label define lonemother_L 0"Not lone mother" 1"Lone mother"
	label values lonemother lonemother_L 
	
	tempfile data
	save `data'
	
	* Legally married - preserving as only calc. for those who are fully productive
	*------------------------------------
	do "$syntax\LegalMarriage - GC edit.do" 
	tempfile marriedhist
	save `marriedhist'
	*------------------------------------
	use `data', clear 
	merge 1:1 respid using `marriedhist'
	drop if _m==2
	drop _m 
	
	* Legally married (incl. historical marriage)
	g married=1				if DEM28a==1 | legalmarriage==1
	replace married=0		if married==. & DEM28a>0
	label define married_L 1"Legally married" 0"Not married"
	label values married married_L 
	label var married "Married"
	ta married 
	
	*Those with more than 1 partner 
	g prevpartner=1 			if LHI02>=2 & LHI02<=20
	replace prevpartner=1		if DEM21==1 & (LHI02>=1 & LHI02<=20)
	replace prevpartner=0 		if LHI01==2 |  LHI02==0 //no previous partner
	replace prevpartner=0		if DEM21==2 & LHI02==1	//no partner now, but had only 1 previous partner
	label values prevpartner YesNo
	label var prevpartner "Had >1 previous partner"
	ta prevpartner
	
	* Number of previous partners 
	g numprevpartner=0 			if LHI02==0
	replace numprevpartner=1 	if LHI02==1
	replace numprevpartner=2	if LHI02>=2
	label define numprevpartner 0"0" 1"1" 2"2+" 
	label values numprevpartner numprevpartner
	label var numprevpartner "Num. of previous partners"
	ta numprevpartner
	
****************** Survey debriefing questions ******************
	
	* Consent for future waves (Yes/No)
	g consent			= 1 	if ConsFutr==1
	replace consent		= 0 	if ConsFutr>=2 & ConsFutr<=3
	replace consent		= 1 	if ConsInfo==1 //They said they needed more info, then said yes 
	label values consent YesNo
	label var consent "Consent for future waves"
	ta consent
	
	* Consent (categories)
	g consent_cat		= 1 if consent==1
	replace consent_cat = 2 if consent==0 | ConsInfo==2
	replace consent_cat = 3 if ConsInfo==1
	label define consent_cat 1"Consent" 2"No consent" 3"Consent after info"
	label values consent_cat consent_cat 
	label var consent_cat "Consent: detailed"
	ta consent_cat
	
	* Difficulty of survey
	gen surv_diff=1 	if SUR01==1
	replace surv_diff=2 if SUR01>=2 & SUR01<=5
	replace surv_diff=3 if SUR01>=3 & SUR01<=5
	replace surv_diff=4 if SUR01==9
	label define surv_diff_L 1"Not at all or slightly difficult" 2"Moderately difficult" 3"Very or extremely difficult" 4"Don't know", replace
	label values surv_diff surv_diff_L
	label var surv_diff "Survey difficulty"
	ta surv_diff
	
	* Survey duration
	gen surv_dur=1 		if SUR03>=1 & SUR03<=2
	replace surv_dur=2 	if SUR03==3
	replace surv_dur=3  if SUR03>=4 & SUR03<=5
	replace surv_dur=4	if SUR03==9
	label define surv_dur_L 1"Longer" 2"As long as expected" 3"Shorter" 4"Don't know", replace
	label values surv_dur surv_dur_L
	label var surv_dur "Survey duration (perceived)"
	ta surv_dur 
	
	* Survey usefulness
	gen surv_use=1		if SUR04>=1 & SUR04<=2
	replace surv_use=2	if SUR04==3
	replace surv_use=3 	if SUR04>=4 & SUR04<=5
	label define surv_use_L 1"Very and extremely useful" 2"Moderately useful" 3"Slightly or not at all useful", replace
	label values surv_use surv_use_L
	label var surv_use "Usefulness of survey"
	ta surv_use
	
	* Survey duration in minutes (perceived)
	g surv_dur_perc=1 		if SUR02>0 & SUR02<=30
	replace surv_dur_perc=2 if SUR02>30 & SUR02<=40
	replace surv_dur_perc=3 if SUR02>40 & SUR02<.
	replace surv_dur_perc=4 if SUR02==9999
	label define surv_dur_perc_L 1"1-30" 2"31-40" 3"41+" 4"DK"
	label values surv_dur_perc surv_dur_perc_L
	label var surv_dur_perc "Perceived time spent on survey"
	
	* Incentive received
	g incentive_rec=1 		if Incentyp>=1 & Incentyp<=2
	replace incentive_rec=0 if Incentyp==3
	label define incentive_rec_L 1"Received" 0"Do not want to receive a voucher"
	label values incentive_rec incentive_rec_L
	label var incentive_rec "Received incentive"
	
	* Incentive amount 
	encode Exp, gen(voucher)
	label define voucher_L 1"10" 2"15" 3"20"
	label values voucher voucher_L
	ta voucher, gen(vouch)
	ci proportion vouch1
	ci proportion vouch2
	ci proportion vouch3
	
	* Day started survey since invitation/reminder
	gen survdate=intdate
	format survdate %td

	g stsurvey_lapse=1 			if (survdate>=td(28sep2022) & survdate<td(07oct2022)) 
	replace stsurvey_lapse=1	if (survdate>=td(12jan2023) & survdate<td(20jan2023)) 
	replace stsurvey_lapse=2	if (survdate>=td(07oct2022) & survdate<td(19oct2022))
	replace stsurvey_lapse=2	if (survdate>=td(20jan2023) & survdate<td(08feb2023))
	replace stsurvey_lapse=3	if (survdate>=td(19oct2022) & survdate<td(12jan2023))
	replace stsurvey_lapse=3	if (survdate>=td(08feb2023) & survdate<=td(19feb2023))
	label define stsurvey_L 1"Started after letter" 2"First reminder" 3"Second reminder", replace
	label values stsurvey_lapse stsurvey_L
	ta stsurvey_lapse
	
	save ggs_internal_clean, replace