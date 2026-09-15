`timescale 1ns / 1ps

//////////////////////////////////////////////////////////////////////////////////
// Engineer: Steven Main
// 
// Create Date: 09/12/2026 04:45:36 PM
// Module Name: fifo_coverage
// Project Name: Initial UVM smoke test
// Description: Smoke test for initial UVM coverage on Vivado. This is the coverage
//    class for compiling the coverage reports of a basic FIFO.
// 
//////////////////////////////////////////////////////////////////////////////////


class fifo_coverage;

    virtual fifo_if vif;

    covergroup fifo_cg @(posedge vif.clk);
    
        cp_wr_en : coverpoint vif.wr_en;
        cp_rd_en : coverpoint vif.rd_en;
        cp_full : coverpoint vif.full;
        cp_empty : coverpoint vif.empty;
        
        
        // testing read and write modes
        wr_rd_cross : cross cp_wr_en, cp_rd_en;
        
        // testing writing with full/non-full space
        wr_full_cross : cross cp_wr_en, cp_full;
        
        // testing reading with empty/non-empty space
        rd_empty_cross : cross cp_rd_en, cp_empty;
        
        cp_empty_transition : coverpoint vif.empty {
            bins empty_to_not_empty = (1 => 0);
        }

    endgroup
    
    function new(virtual fifo_if vif);
        this.vif = vif;
        fifo_cg = new();
    endfunction
    
endclass
