// fsmeight.v - Verilog module
module fsmeight (
    input wire clk,
    input wire rst,
    input wire in ,
    output     det
);

  // STATE DEFINITIONS

  localparam S0 = 3'd0;  // RESET
  localparam S1 = 3'd1;  // 0    IS DETECTED
  localparam S2 = 3'd2;  // 01   IS DETECTED
  localparam S3 = 3'd3;  // 011  IS DETECTED
  localparam S4 = 3'd4;  // 0110 IS DETECTED


  // STATE FLIPFLOPS

  reg [2:0] state, next_state;

  // NEXT STATE COMBINATIONAL LOGIC

  always @(*) begin
    case(state)
      S0: next_state = in? S0: S1;
      S1: next_state = in? S2: S1;
      S2: next_state = in? S3: S1;
      S3: next_state = in? S0: S4;
      S4: next_state = in? S2: S1;
 default: next_state = S0;
    endcase
  end

  // STATE TRANSITION LOGIC

  always @(posedge clk) begin
    if(reset) state <= S0;
    else      state <= next_state;
  end


  // OUTPUT LOGIC

  assign det = (state == S4);
endmodule
