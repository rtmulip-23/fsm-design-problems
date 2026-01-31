// PROBLEM - 12 : AUTOMATIC DOOR SYSTEM (SENSOR - TRIGGERED)
// Design a Moore FSM to control an automatic sliding door using a presence sensor

// I AM ASSUMING LIKE OPENING TAKES  N = 3 CYCLES
//               STAYS OPEN FOR MINIMUM  M = 4 CYLCES
//                    CLOSING TAKES K = 2 CYLCES


module fsmtwelve (
    input wire clk,
    input wire rst,
    input wire sensor,
    output door_open ,
    output door_close
);

  // DEFINE THE STATES

  localparam CLOSE   = 2'd0;
  localparam OPENING = 2'd1;
  localparam OPEN    = 2'd2;
  localparam CLOSING = 2'd3;


  // STATE FLIPFLOPS

  reg [1:0] state, next_state;

  // COUNTER INTERNAL
  reg [2:0] cnt;

  // NEXT STATE COMBINATIONAL LOGIC
  
  always @(*) begin
    case(state)
      CLOSE  : next_state   = sensor? OPENING  : CLOSE;
      OPENING: next_state   = (cnt==3'd2)? OPEN: OPENING;
      OPEN   : next_state   = sensor ? OPEN    : ((cnt==3'd3)?CLOSING: OPEN);
      CLOSING: next_state   = sensor ? OPENING : ((cnt==3'd1)?CLOSE:CLOSING);
      default: next_state = CLOSE;
    endcase
  end

  // STATE TRANSITION LOGIC
  
  always @(posedge clk) begin
    if(rst) begin
        cnt   <= 3'd0;
        state <= CLOSE;
    end

    else    begin
       state <= next_state;
       case(state)
         CLOSE  : cnt <= 0;
         OPENING: begin
          if(cnt==3'd2) cnt <= 0;
          else          cnt <= cnt + 1;
         end
         OPEN   : begin
          if(cnt==3'd3) cnt <= 0;
          else          cnt <= cnt + 1;
         end
         CLOSING: begin
          if(cnt==3'd1) cnt <= 0;
          else          cnt <= cnt + 1;
         end
         default: cnt <= 0;
       endcase
    end
  end



  
  // OUTPUT LOGIC

  assign door_close = (state == CLOSE);
  assign door_open  = (state == OPEN );

endmodule