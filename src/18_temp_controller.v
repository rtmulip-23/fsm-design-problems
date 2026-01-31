// fsmeighteen.v - Verilog module
module fsmeighteen (
    input wire clk,
    input wire rst,
    input wire gt ,
    input wire lt,
    output    c_on

);
/// I AM ABSTRACTING LOGIC THAT CALCULATES GT AND LT AND ASSIUMING ITS SIMPLE COMPARISON AND SICNE FOR COMPARISON I HAVE TO WORRY ABOUT DATA WIDTHS OF TEMPERAURE I AM NOT GOING INTO IT

// DEFINE STATES

localparam OFF = 1'b0;
localparam  ON = 1'b1;

// STATE REGISTERS

reg state, next_state;

// NEXT STATE COMBINATIONAL LOGIC

always @(*) begin
  case(state) 
     OFF : next_state = gt? ON: OFF;
     ON  : next_state = lt? OFF: ON;
  default: next_state = OFF;
  endcase
end


// STATE TRANSITION LOGIC

always @(posedge clk) begin
  if(rst) state <= OFF;
  else    state <= next_state;
end


// OUTPUT LOGIC

assign c_on = (state == ON);

  
endmodule
