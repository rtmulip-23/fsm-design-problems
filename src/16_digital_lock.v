// fsmsixteen.v - Verilog module 
// UNLOCK SEQUENCE = 1011
module fsmsixteen (
    input wire clk,
    input wire rst,
    input wire in ,
    output  unlock
);

    // DEFINE THE STATES
    
    localparam IDLE = 3'd0; // NOTHING
    localparam S0   = 3'd1; // 1 is Detected
    localparam S1   = 3'd2; // 10 is Detected
    localparam S2   = 3'd3; // 101 is Detected
    localparam S3   = 3'd4; // 1011 is Detected

    // DEFINE STATE FLIPFLOPS 

    reg [2:0] state , next_state;
    
    // NEXT STATE LOGIC

    always @(*) begin
      case(state)
        IDLE:  next_state = in? S0: IDLE;
        S0  :  next_state = in? IDLE: S1;
        S1  :  next_state = in? S2: IDLE;
        S2  :  next_state = in? S3: IDLE;
        S3  :  next_state = IDLE;
     default:  next_state = IDLE;
      endcase
    end



    // STATE TRANSITION

    always @(posedge clk) begin
      if(rst) state <= IDLE;
      else    state <= next_state;
    end

    // OUTPUT COMBINATIONAL LOGIC

    assign unlock = (state == S3);

endmodule
