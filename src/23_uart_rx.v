// fsm23.v - Verilog module
module uart_rx (
    input wire      clk,
    input wire      rst,
    input wire       rx,
    output         done,
    output   [7:0] dout
);

// DEFINE STATES 

localparam WAIT_START = 3'd0;
localparam CNF_START  = 3'd1;
localparam RX_STATE   = 3'd2;
localparam WAIT_STOP  = 3'd3;
localparam DONE       = 3'd4;
localparam ERROR      = 3'd5;


reg [2:0] state,  next_state;
reg [2:0] cnt;          // FOR  COUNTING DATA BITS

reg [3:0] baud_counter; // FREE RUNNING COUNTER

wire       baudtick  ;
wire  half_baud_tick  ;

reg rx_latch1;
reg rx_latch;
reg rx_latch_old;


// 2 FLOP SYCHRONIZER

always @(posedge clk) begin
  if(rst) begin
    rx_latch       <= 0;
    rx_latch1      <= 0;
    rx_latch_old   <= 0;
  end

  else    begin
    rx_latch1 <= rx;
    rx_latch  <= rx_latch1;
    rx_latch_old<=rx_latch;
  end
end

assign       baudtick = (baud_counter==4'd15);
assign  half_baud_tick = (baud_counter==4'd7);

// FREE RUNNING COUNTER

always @(posedge clk) begin
  if(rst) baud_counter <= 0;  
  else if((state==WAIT_START)&&(next_state==CNF_START)) baud_counter <= 0;
  else    baud_counter <= baudtick? 4'd0 : (baud_counter + 1);
end

reg [7:0] out_latch;


// NEXT STATE COMBINATIONAL LOGIC

always @(*) begin
  case(state)
    WAIT_START: next_state = (!rx_latch&&rx_latch_old)? CNF_START: WAIT_START;
    CNF_START : next_state = half_baud_tick&&(!rx_latch)? RX_STATE : half_baud_tick? WAIT_START: CNF_START;
    RX_STATE  : next_state = (cnt==3'd7)&&baudtick? WAIT_STOP: RX_STATE  ;
    WAIT_STOP : next_state = baudtick&&rx_latch? DONE     : baudtick? ERROR : WAIT_STOP;
    DONE      : next_state = baudtick?    WAIT_START       : DONE      ;
    ERROR     : next_state = rx_latch?               WAIT_START: ERROR     ;
    default   : next_state = WAIT_START ;
  endcase
end


// STATE TRANSITION LOGIC

always @(posedge clk) begin
  if(rst) state <= WAIT_START;
  else    state <= next_state;
end

// DATAPATH LOGIC

always @(posedge clk) begin
  if(rst) begin
    cnt <= 0;
    out_latch <= 0;

  end

  else begin
    case(state)
       CNF_START: cnt <= 0;
       RX_STATE : begin
        if(baudtick) begin
          out_latch[cnt] <= rx_latch;
          cnt            <= cnt +  1;
        end
        else               begin
          out_latch[cnt] <= out_latch[cnt];
                    cnt  <= cnt;
        end
       end
       default : cnt<= 0;
    endcase
  end
end



// OUTPUT LOGIC

assign done = (state==DONE);
assign dout = (state==DONE)?out_latch:8'b0;

    
endmodule
