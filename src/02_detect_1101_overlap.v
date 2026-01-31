// DETECT THE SEQUENCE - 1101 OVERALAPPING

module fsmtwo (
    input wire clk,
    input wire rst,
    input wire in ,
    output wire det
);


// STATE DEFINITIONS

localparam S0 = 2'd0;
localparam S1 = 2'd1;
localparam S2 = 2'd2;
localparam S3 = 2'd3;

// DEFINING STATE FLOPS

reg [1:0] state , next_state;


// NEXT STATE LOGIC

always @(*) begin
  case(state)
       S0: next_state = in? S1: S0;
       S1: next_state = in? S2: S0;
       S2: next_state = in? S2: S3;
       S3: next_state = in? S1: S0;
  default: next_state = S0;
  endcase
end

// STATE TRANSITION LOGIC

always @(posedge clk) begin
 if(rst) state <= S0;
 else      state <= next_state;

end

assign det = (state==S3) & in;

endmodule
