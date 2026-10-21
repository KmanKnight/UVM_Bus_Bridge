`include "uvm_macros.svh"

package ahb_pkg;
	import uvm_pkg::*;
	import seq_pkg::*;
	
	`include "ahb_monitor.sv"
	`include "ahb_driver.sv"
	`include "ahb_agent.sv"

endpackage