// VENDING MACHINE FSM

// COINS ARE INPUTED ONE PER CYCLE 

module fsmfifteen (
    input wire clk,
    input wire rst,
    input wire five,
    input wire ten ,
    input wire twnt,
    output    dispense,
    output    change_five,
    output    change_ten 
);

// DEFINE THE STATES

localparam IDLE        = 2'd0;
localparam FIVE        = 2'd1;
localparam  TEN        = 2'd2;
localparam FIFTEEN     = 2'd3;



// DECLARE THE STATE FLIPFLOPS

reg [1:0] state, next_state;


// NEXT STATE COMBINATIONAL LOGIC


always @(*) begin
  next_state = state;
  case(state)
     IDLE    :  next_state = twnt              ? FIFTEEN: (ten? TEN: (five? FIVE: IDLE)) ;
     FIVE    :  next_state = (twnt||ten)       ? FIFTEEN: (five?TEN:              FIVE ) ;
     TEN     :  next_state = (twnt||ten||five) ? FIFTEEN:                           TEN  ;
     FIFTEEN :  next_state = IDLE;

  endcase
end

reg twn_latch;
reg ten_latch;



// STATE TRANSITION LOGIC

always @(posedge clk) begin
  if(rst) state <=       IDLE;
  else      state <= next_state;
end


//COIN LATCH

always @(posedge clk) begin

  if(rst) begin
    twn_latch <= 0;
    ten_latch <= 0;
  end
  
  else if(next_state == FIFTEEN) begin
    if(twnt) twn_latch <= 1;
    else if(ten) ten_latch <= 1;
  end

  else begin
    twn_latch <= 0;
    ten_latch <= 0;
  end

end

// OUTPUT LOGIC

assign dispense = (state == FIFTEEN);

// CHANGE LOGIC

assign change_five    = (state==FIFTEEN)&&(ten_latch||twn_latch);
assign change_ten     = (state==FIFTEEN)&&(twn_latch);




endmodule
