// UART TRANSMITTER

module fsm22(
    input wire         clk,
    input wire         rst,
    input wire [7:0]   din,
    input wire    baudtick,
    input wire    tx_start,
    output              tx,
    output            done
);

// DEFINE THE STATES

localparam WAIT_TX_START = 3'd0;
localparam SEND_TX_START = 3'd1;
localparam      TX_BUSY  = 3'd2;
localparam SEND_TX_STOP  = 3'd3;
localparam      TX_DONE  = 3'd4;


// STATE REGISTER

reg [2:0] state, next_state;

// DATA PATH REGISTERS

reg [2:0] cnt  ;  // COUNTER
reg [7:0] dltch;
reg   req_latch;


always @(posedge clk) begin
  if(rst) begin
    req_latch <= 0;
    dltch     <= 0;
  end
  else if(state==WAIT_TX_START) begin
    req_latch <= req_latch|tx_start;
    dltch     <= (req_latch|tx_start)?din : dltch;
  end
  else req_latch  <= 0;

end
// NEXT STATE COMBINATIONAL LOGIC
always @(*)  begin
  case(state)
    WAIT_TX_START: next_state = baudtick&&req_latch? SEND_TX_START: WAIT_TX_START;
    SEND_TX_START: next_state = baudtick?TX_BUSY: SEND_TX_START                 ;
          TX_BUSY: next_state = (cnt==3'd7)&&(baudtick)?SEND_TX_STOP: TX_BUSY   ;
    SEND_TX_STOP : next_state = baudtick ? TX_DONE   : SEND_TX_STOP             ;
         TX_DONE : next_state = baudtick ?WAIT_TX_START :TX_DONE                ;
    default      : next_state = WAIT_TX_START                                   ;
  endcase
end


// STATE TRANSITION
always@(posedge clk) begin
  if(rst) state <= WAIT_TX_START;
  else    state <= next_state;
end

// DATA PATH LOGIC
always @(posedge clk) begin
  if(rst) begin 
    cnt   <= 0;
  end
  else    begin
    case(state)
      SEND_TX_START: begin
        cnt <= 0      ;
      end
      TX_BUSY      : cnt <= baudtick? (cnt + 1): cnt ;
      SEND_TX_STOP : cnt <= 0;
    endcase
  end
end

// OUTPUT LOGIC

assign tx     = (state==TX_BUSY)?dltch[cnt]:((state==SEND_TX_START)?1'b0:1'b1);
assign done   = (state==TX_DONE);

endmodule
