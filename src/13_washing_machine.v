// WASHING MACHINE CONTROLLLER 

module fsmthirteen (
    input wire clk,
    input wire rst,
    input wire start,
    output    wash,
    output    rinse,
    output    spin,
    output    done
);

// DEFINE THE STATES

localparam IDLE  = 3'd0;
localparam WASH  = 3'd1;
localparam RINSE = 3'd2;
localparam SPIN  = 3'd3;
localparam DONE  = 3'd4;


// DEFINING STATE FLIPFLOPS

reg [2:0] state, next_state;

reg [2:0] cnt;

// NEXT STATE LOGIC COMBINATIONAL

always @(*)  begin
  case(state)
    IDLE : next_state = start      ? WASH : IDLE ;
    WASH : next_state = (cnt==3'd4)? RINSE: WASH ;
    RINSE: next_state = (cnt==3'd2)? SPIN : RINSE;
    SPIN : next_state = (cnt==3'd3)? DONE : SPIN ;
    DONE : next_state = DONE;
    default: next_state = IDLE;
  endcase

end


// STATE TRANSITION LOGIC

always @(posedge clk) begin
  if(rst) state <= IDLE;
  else    state <= next_state;
end


// COUNTER UPDATES

always @(posedge clk) begin
  if(rst) cnt <= 0;
  else if((state!=next_state)||(state==IDLE)||(state==DONE))cnt <= 0;
  else cnt <= cnt + 1;
end

// OUTPUT LOGIC

assign done  = (state == DONE);
assign wash  = (state == WASH);
assign rinse = (state == RINSE);
assign spin  = (state == SPIN);


endmodule
