# For downloading the HTML files

1. Make sure you ran the simulation first

2. Navigate to your xsim folder in the TCL console 
	Ex: cd C:/Users/stega/FIFO_coverage_test/FIFO_coverage_test.sim/sim_1/behav/xsim
	
3. Run **glob -nocomplain \*cov\* ** to check for the file. You should see **xsim.covdb**.

4. Run the following command: xcrg -report_format html -dir xsim.covdb -report_dir coverage_report
	This will generate a folder **coverage_report** after reading the data in xsim.covdb.
	
5. Navigate to the folder's **functionalCoverageReport**, there should be three HTML files: 
	dashboard.html, groups.html, and grp0.html. group0.html contains evidence of the coverpoints,
	cross, and transition bin. Please add these three files with your logs.
