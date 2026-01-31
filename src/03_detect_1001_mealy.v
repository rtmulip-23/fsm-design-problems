// DETECT "1001"  MEALY OVERLAPPING TYPE
module fsmthree (
    input wire clk,
    input wire rst,
    input wire in ,
   output wire det
);

  // STATE DEFINITIONS

  localparam S0 = 2'd0; // NO ONE IS DETECTED
  localparam S1 = 2'd1; // "1"    IS DETECTED
  localparam S2 = 2'd2; // "10"   IS DETECTED
  localparam S3 = 2'd3; // "100"  IS DETECTED

  // DECLARING STATE FLIPFLOPS

  reg [1:0] state, next_state;

  // NEXT STATE COMBINATIONAL LOGIC

  always @(*) begin
    case(state)
       S0: next_state = in? S1: S0;
       S1: next_state = in? S1: S2;
       S2: next_state = in? S1: S3;
       S3: next_state = in? S1: S0;
  default: next_state = S0;
    endcase
  end

  // STATE TRANSITION LOGIC

  always @(posedge clk) begin
    if(rst) state <= S0;
    else      state <= next_state;
  end

  // OUTPUT LOGIC

  assign det = (state == S3) & in;

endmodule
