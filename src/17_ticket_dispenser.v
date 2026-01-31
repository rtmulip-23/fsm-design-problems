// fsmseventeen.v - Verilog module
module fsmseventeen (
    input wire clk,
    input wire rst,
    input wire five,
    input wire ten ,
    output dispense,
    output change   // ONLY 5 IS THE POSSIBILITY IN THIS CASE
    
);

// ASSUMPTION IS FIVE AND TEN CANT GO HIGH AT SAME TIME ..FORMALLY BOTH ARE EXCLUSIVE PULSES
// DEFINE THE STATES

localparam S0 = 3'd0;   //  0 STATE
localparam S1 = 3'd1;   //  5 STATE
localparam S2 = 3'd2;   // 10 STATE
localparam S3 = 3'd3;   // 15 STATE
localparam S4 = 3'd4;   // 20 STATE


// STATE REGISTER DECLARATAION

reg [2:0] state, next_state;
reg                chng    ;

// NEXT STATE COMBINATIONAL LOGIC

always @(*) begin

  case(state)
    S0: next_state = ten?        S2: (five? S1: S0);
    S1: next_state = ten?        S3: (five? S2: S1);
    S2: next_state = ten?        S4: (five? S3: S2);
    S3: next_state = (ten||five)?S4:            S3;
    S4: next_state = S0;
    default: next_state = S0;
  endcase
end

// STATE TRANSITION LOGIC

always @(posedge clk) begin
  if(rst) begin
     state <= S0;
     chng  <=  0;
  end

  else    begin
    state <= next_state;
    chng  <=(state==S3)&&ten;
  end

end



// OUTPUT LOGIC
assign dispense = (state == S4);

// CHANGE LOGIC
assign change  = chng          ;

endmodule
