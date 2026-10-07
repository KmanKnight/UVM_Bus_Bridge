//////////////////////////////////////////////////////////////////////////////////
// Company: Texas State 
// Engineer: Trey Fields
// 
// Create Date: 23.09.2026 10:33:55
// Design Name: Bridge
//Module Name: AHB-APB Bridge
//Project Name: AHB-APB Bridge
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - Single Transfer
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////

module ahb_apb_bridge(
    //Host Side
    input logic HCLK,HRESETn,HWRITE,HSEL,HREADY_IN,
    input logic [31:0] HADDR,HWDATA,
    input logic [1:0] HTRANS,
    input logic [2:0] HSIZE,HBURST,
    output logic HREADY_OUT,HRESP,
    output logic [31:0] HRDATA,

    //peripheral side
    output logic [31:0] PADDR,PWDATA,
    output logic PSEL,PENABLE,PWRITE, PRESETn,
    input logic [31:0] PRDATA,
    input logic PREADY,PSLVERR
    );
    
   
    
    // AHB HTRANS Encodings
    localparam logic [1:0] HTRANS_IDLE   = 2'b00;
    localparam logic [1:0] HTRANS_BUSY   = 2'b01;
    localparam logic [1:0] HTRANS_NONSEQ = 2'b10;
    localparam logic [1:0] HTRANS_SEQ    = 2'b11;
    
	//Internal enums for waveform simplicity --Ks
	typedef enum logic [1:0] {
		HT_IDLE 	= 2'b00,
		HT_BUSY 	= 2'b01,
		HT_NONSEQ 	= 2'b10,
		HT_SEQ 		= 2'b11
		} HT_ENUM_T;
	typedef enum logic [2:0] {
	   HS_BYTE         = 3'b000,
	   HS_HALFWORD     = 3'b001,
	   HS_WORD         = 3'b010,
	   HS_DOUBLEWORD   = 3'b011
	   } HS_ENUM_T;
	typedef enum logic [2:0] {
	   HB_SINGLE   = 3'b000,
	   HB_INCR     = 3'b001,
	   HB_INCR4    = 3'b011,
	   HB_INCR8    = 3'b101,
	   HB_INCR16   = 3'b111
	   } HB_ENUM_T;
	
	//Declaration of Internal enums --Ks
	HT_ENUM_T ENUMED_HTRANS;
	HS_ENUM_T ENUMED_HSIZE;
	HB_ENUM_T ENUMED_HBURST;
	
	assign ENUMED_HTRANS = HT_ENUM_T'(HTRANS);
	assign ENUMED_HSIZE  = HS_ENUM_T'(HSIZE);
	assign ENUMED_HBURST = HB_ENUM_T'(HBURST);
	
    //Bridge FSM State Definition 
    typedef enum logic [1:0] {
        IDLE,
        APB_SETUP,
        APB_ACCESS
        } state_t;
        
        state_t state, next_state;
    
    logic [31:0] addr_reg;
    logic [31:0] wdata_reg;
    logic        write_reg;


    // State Register
    always_ff @(posedge HCLK or negedge HRESETn) 
        if (!HRESETn)
            state <= IDLE;
        else
            state <= next_state;
    
    always_comb 
    begin

    // Default: remain in current state
    next_state = state;

    case (state)

        IDLE: 
            if (HSEL && HREADY_IN && (HTRANS == HTRANS_NONSEQ))
                next_state = APB_SETUP;
        

        APB_SETUP: 
            next_state = APB_ACCESS;
        

        APB_ACCESS:
            if (PREADY)
                next_state = IDLE;
        

        default: 
            next_state = IDLE;
        

    endcase
    end
    always_ff @(posedge HCLK or negedge HRESETn) begin

    if (!HRESETn) begin
        addr_reg  <= 32'b0;
        wdata_reg <= 32'b0;
        write_reg <= 1'b0;
        PRESETn   <= 1'b0;
    end

    else if (
        (state == IDLE) &&
        HSEL &&
        HREADY_IN &&
        (HTRANS == HTRANS_NONSEQ)
    )begin
        PRESETn   <= 1'b1;
        addr_reg  <= HADDR;
        wdata_reg <= HWDATA;
        write_reg <= HWRITE;
     end 
     else PRESETn   <= 1'b1;
    end
    // APB Output Logic
    always_comb begin

    // Captured AHB transaction becomes APB transaction
    PADDR  = addr_reg;
    PWDATA = wdata_reg;
    PWRITE = write_reg;

    // Default APB control signals
    {PSEL,PENABLE}= {1'b0,1'b0};

    case (state)

        APB_SETUP:
            {PSEL,PENABLE}= {1'b1,1'b0};

        APB_ACCESS:
            {PSEL,PENABLE}= {1'b1,1'b1};

        default:
            {PSEL,PENABLE}= {1'b0,1'b0};

    endcase
    end
    
    // AHB Response Logic
    always_comb begin

    // Default AHB outputs
    HREADY_OUT = 1'b1;
    HRESP      = 1'b0;
    HRDATA     = 32'b0;

    case (state)

        IDLE:
            HREADY_OUT = 1'b1;

        APB_SETUP:
            HREADY_OUT = 1'b0;

        APB_ACCESS: 
            if (PREADY) begin
                HREADY_OUT = 1'b1;
                if (!write_reg)
                    HRDATA = PRDATA;
            end
            else 
                HREADY_OUT = 1'b0;

        default:
            HREADY_OUT = 1'b1;

    endcase
    end
endmodule