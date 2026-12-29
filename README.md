# GGS-incentive-analysis-syntax
Stata syntax for the incentive experiment in the UK GGS Wave I 

The original data needs to be downloaded from the UK Data Service for registered users. Data is under this reference: Perelli-Harris, B., Maslovskaya, O., Berrington, A. (2024). United Kingdom Generations and Gender Survey, 2022-2023: Special Licence Access. [data collection]. UK Data Service. SN: 9247, DOI: http://doi.org/10.5255/UKDA-SN-9247-1

In the syntax, we call the 'original' downloaded data as "UKGGS1_datafile" for brevity. 

The syntax are organised as follows:
1. 0_dataclean: Cleans the original datafile to create the 'ggs_internal_clean' datafile, which is then used in the following two syntax.
2. 1_chisquaredtest_bytable: Chi-squared tests by incentive groups across multiple conditions (i.e., stages) 
3. 2_representativeness: Average characteristics by incentive groups across multiple conditions. Census data is obtained separately through government websites. Please contact authors if you require further information
