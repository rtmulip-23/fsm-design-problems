// DESIGN A ONE CYCLE PULSE GENERATOR (EDGE DETECTOR)

module fsmten (
    input wire clk,
    input wire rst,
    input wire in ,
    output reg det
);

 // STATE DEFINITIONS

 localparam IDLE  = 2'd0;
 localparam PULSE = 2'd1;
 localparam HIGH  = 2'd2;


// DEFINING STATE REGISTERS

reg [1:0] state, next_state;

// NEXT STATE COMBINATIONAL LOGIC

always @(*) begin
  case(state)
    IDLE : next_state = in? PULSE: IDLE;
    PULSE: next_state = in? HIGH : IDLE;
    HIGH : next_state = in? HIGH : IDLE;
  endcase
end

// STATE TRANSITION LOGIC

always @(posedge clk) begin
  if(rst) state <= IDLE;
  else      state <= next_state;
end

// OUTPUT LOGIC

always @(posedge clk) begin
  if(rst) det <= 0;
  else  if(state == PULSE) det <= 1;
  else  det <= 0;
end
endmodule
