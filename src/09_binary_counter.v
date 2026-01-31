//  DESIGN A 2 BIT UP COUNTER ( BINARY )

module fsmnine (
    input wire   clk,
    input wire   rst,
    output [1:0] count
);
 

 // STATE DEFINITIONS

 localparam S0 = 2'd0;
 localparam S1 = 2'd1;
 localparam S2 = 2'd2;
 localparam S3 = 2'd3;

 // STATE FLIPFLOP DECLARATION

 reg [1:0] state, next_state;

 // NEXT STATE COMBINATIONAL LOGIC
 
 always @(*) begin
  case(state) 
     S0: next_state = S1;
     S1: next_state = S2;
     S2: next_state = S3;
     S3: next_state = S0;
default: next_state = S0; 
  endcase
 end

// STATE TRANSITION LOGIC

always @(posedge clk) begin
  if(rst) state <= S0;
  else    state <= next_state;
end

// OUTPUT LOGIC

assign count = state;


endmodule
