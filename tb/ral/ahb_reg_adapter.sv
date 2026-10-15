class ahb_reg_adapter extends uvm_reg_adapter;
	
	`uvm_object_utils(ahb_reg_adapter)
	
	function new (string name = "ahb_reg_adapter");
		super.new(name);
	endfunction
	
	virtual function uvm_sequence_item reg2bus (const ref uvm_reg_bus_op rw);
	
		ahb_seq_item tr;
		
		tr = ahb_seq_item::type_id::create("tr");
		
		tr.HADDR = rw.addr;
		tr.HWRITE = (rw.kind == UVM_WRITE);
		tr.HWDATA = rw.data;
		
		tr.HSIZE = 3'b010;
		tr.HBURST = 3'b000;
		tr.HTRANS = 2'b10;
		tr.HSEL = 1;
		tr.HREADY_IN = 1;
		tr.HRESETn = 1;
		
		return tr;
	
	endfunction
	
	virtual function void bus2reg(uvm_sequence_item bus_item, ref uvm_reg_bus_op rw);
	
		ahb_seq_item tr; 
	
		if(!$cast(tr, bus_item)) begin
			`uvm_fatal("AHB_REG_ADAPTER", "Expected ahb_seq_item")
		end
		
		rw.kind = tr.HWRITE ? UVM_WRITE : UVM_READ;
		rw.addr = tr.HADDR;
		rw.data = tr.HWRITE ? tr.HWDATA : tr.HRDATA;
		rw.n_bits = 32;
		rw.status = (tr.HRESP === 1'b0) ? UVM_IS_OK : UVM_NOT_OK;	
	
	endfunction
	
	endfunction
	
endclass