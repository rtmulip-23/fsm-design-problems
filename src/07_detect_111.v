// DETECT "111" (RESET ON 0) 
module fsmseven (
    input wire clk,
    input wire rst,
    input wire in ,
    output     det 
);

    // STATE DEFINITIONS

    localparam S0 = 2'd0; // RESET STATE NO ONE IS DETECTED
    localparam S1 = 2'd1; // "1"   IS DETECTED
    localparam S2 = 2'd2; // "11"  IS DETECTED
    localparam S3 = 2'd3; // "111" IS DETECTED

    // STATE FLIPFLOPS DECLARATION

    reg [1:0] state, next_state;

    // NEXT STATE COMBINATIONAL LOGIC

    always @(*) begin
      case(state)
        S0: next_state = in? S1: S0;
        S1: next_state = in? S2: S0;
        S2: next_state = in? S3: S0;
        S3: next_state = in? S3: S0;
   default: next_state = S0; 
      endcase
    end

    // STATE TRANSITION LOGIC

    always @(posedge clk) begin
      if(rst) state <= S0;
      else    state <= next_state;
    end

    // OUTPUT LOGIC

    assign det = (state == S3);

endmodule
