// fsm22b.v - Verilog module
module uart_tx (
    input wire clk,
    input wire rst,
    input wire[7:0] din,
    input wire baudtick,
    input wire tx_start,
   output wire tx,
   output wire done
);


 // PARAMETERS
 
 localparam IDLE  = 3'd0;
 localparam START = 3'd1;
 localparam DATA  = 3'd2;
 localparam STOP  = 3'd3;

 reg [2:0] state, next_state;
 reg [2:0] cnt;
 reg [7:0] dltch;


// STATE REGISTER 
 always @(posedge clk) begin
  if(rst) state <= IDLE;
  else    state <= next_state;
 end


 // NEXT STATE LOGIC

 always @(*) begin
  next_state = state;
  case(state)
     IDLE:  if(tx_start)           next_state = START ;
     START: if(baudtick)           next_state = DATA  ;
     DATA:  if(baudtick && cnt==7) next_state = STOP;
     STOP:  if(baudtick) next_state = IDLE;
  endcase
 end

// DATA PATH (Counter & Shift Register)

always @(posedge clk) begin
  if(rst) begin
    cnt   <= 0;
    dltch <= 0;
  end else begin
    case(state)
       IDLE:begin
         if(tx_start) dltch <= din;
         cnt <= 0;
       end
       DATA: begin
        if(baudtick) cnt <= cnt + 1;
       end

    endcase
  end
end


// OUTPUT LOGIC

assign tx = (state == START)? 1'b0: (state == DATA)? dltch[cnt]: 1'b1;

assign done = (state == IDLE);


endmodule
