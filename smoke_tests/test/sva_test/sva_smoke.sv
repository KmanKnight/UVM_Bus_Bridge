`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Engineer: Luther Silva
// 
// Create Date: 09/13/2026 10:24:48 PM
// Module Name: sva_smoke
// Project Name: Initial UVM smoke test
// Description: Smoke test to make sure that SystemVerilog Assertions are working
// 
//////////////////////////////////////////////////////////////////////////////////

module sva_smoke(
  input logic clk,
  input logic rst_n,
  input logic wr_en,
  input logic rd_en,
  input logic empty
    );

int unexpected_fails = 0;
int deliberate_fails = 0;

// correct assertion
// writing to the empty fifo makes it nonempty
property p_write_equals_nonempty;
    @(posedge clk)
    disable iff (!rst_n)
    (empty && wr_en && !rd_en) |=> !empty;
endproperty

write_equals_nonempty:
    assert property(p_write_equals_nonempty)
    else begin
        unexpected_fails++;
    end
 
// deliberately failing assertion
// writing to the empty fifo leaves it empty
property p_deliberate_fail;
    @(posedge clk)
    disable iff (!rst_n)
    (empty && wr_en && !rd_en) |=> empty;
endproperty

deliberate_failure:
    assert property (p_deliberate_fail)
    else begin
        deliberate_fails++;
    end

// report for the end of the sim
final begin
    $display("unexpected failures: %0d", unexpected_fails);
    $display("deliberate failures: %0d", deliberate_fails);
    
    if (unexpected_fails == 0 && deliberate_fails == 1) begin
        $display("Smoke Test Passed");
    end
    else begin
        $display("Smoke Test Failed");
    end
end

endmodule

