`include "uvm_macros.svh"

package test_pkg;
	import uvm_pkg::*;
	import ahb_pkg::*;
	import seq_pkg::*;
	import apb_pkg::*;
	import env_pkg::*;
	
	`include "init_reset_test.sv"
	`include "single_write_test.sv"
	`include "single_read_test.sv"
	`include "lib_test.sv"
	`include "register_transfer_test.sv"
	`include "multi_reset_test.sv"
	`include "mid_reset_test.sv"
	`include "address_error_test.sv"
	`include "multi_transfer_test.sv"
	`include "soft_reset_test.sv"
	`include "reg_base_test.sv"
	`include "stall_transfer_test.sv"
	`include "target_error_init_test.sv"
	`include "timeout_error_init_test.sv"
	`include "timeout_stall_test.sv"
	`include "write_read_read_stall_test.sv"
	`include "mid_beat_en_test.sv"
	//`include "register_transfer_test.sv"
	`include "reg_reset_test.sv"
	`include "reg_rw_test.sv"
	`include "soft_reset_mid_transfer_test.sv"
	
endpackage