interface fifo_if (input logic clk);

    logic rst_n, wr_en, rd_en;
    logic [7:0] wr_data, rd_data;
    logic full, empty;

    clocking cb @(posedge clk);
        default input #1step output #1;
        output wr_en, rd_en, wr_data;
        input rd_data, full, empty;
    endclocking
    
    modport DRIVER (clocking cb, output rst_n);
    modport MONITOR (input clk, rst_n, wr_en, rd_en, wr_data, rd_data, full, empty);
endinterface 