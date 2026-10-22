`include "uvm_macros.svh"

package test_pkg;
	import uvm_pkg::*;
	import ahb_pkg::*;
	import seq_pkg::*;
	import apb_pkg::*;
	import env_pkg::*;
	
	`include "single_write_test.sv"
	`include "single_read_test.sv"
	`include "reg_base_test.sv"
	`include "reg_reset_test.sv"
	`include "reg_rw_test.sv"
	
endpackage