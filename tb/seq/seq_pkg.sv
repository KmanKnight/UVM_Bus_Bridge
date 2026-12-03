`include "uvm_macros.svh"

package seq_pkg;
    import uvm_pkg::*;


	`include "ahb_seq_item.sv"
	`include "ahb_sequencer.sv"
	`include "base_seq.sv"
	`include "reset_seq.sv"
	`include "register_transfer_seq.sv"
	`include "single_write_seq.sv"
	`include "single_read_seq.sv"
	`include "bridge_seq_lib.sv"
	`include "address_error_seq.sv"
	`include "multi_transfer_seq.sv"
	`include "mid_reset_seq.sv"
	`include "mid_beat_en_seq.sv"
//	`include "soft_reset_seq.sv"
    `include "C:/Users/stega/ral_implementation_dev/ral_implementation_dev.srcs/sources_1/new/soft_reset_seq.sv"
	`include "stall_transfer_seq.sv"
	`include "target_error_init_seq.sv"
	`include "timeout_error_init_seq.sv"
	`include "timeout_stall_seq.sv"
	`include "write_read_read_stall_seq.sv"
	`include "soft_reset_mid_transfer_seq.sv"

	
endpackage