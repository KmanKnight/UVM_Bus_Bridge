You can change the constraints in fifo_seq_item.sv to change the distribution weights. Make sure the other files are removed from Vivado before running.

To Set Seed:
`set_property -name {xsim.simulate.xsim.more_options} -value {-sv_seed SEED } -objects \[get_filesets sim_1]`

For the log, copy the console report as shown in `\smoke_tests\log\randomization\randomization_KS_Machine_1\tclconsole.log`