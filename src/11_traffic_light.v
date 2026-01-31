// FSM ELEVEN:  TRAFFIC LIGHT CONTROLLER 
// GOAL      :  DESIGN A  TRAFFIC CONTROLLER FOR A 4-WAY INTERSECTION

// DESIGN A MOORE FSM FOR A 2 ROAD TRAFFIC CONTROLLER WITH MAIN ROAD PRIORITY
// INPUTS : CLK , RESET, SIDE REQ

// OUTPUTS : MAIN ROAD - RED, YELLOW, GREEN
// OUTPUTS : SIDE ROAD - RED, YELLOW, GREEN

// FOR NOW LETS GREEN COUNT = 5 , YELLOW COUNT = 4

module fsmeleven (
    input wire clk,
    input wire rst,
    input wire sensor,


    // MAIN ROAD RED, YELLOW, GREEN
    output mr,
    output my,
    output mg,

    // SIDE ROAD RED, YELLOW, GREEN
    output sr,
    output sy,
    output sg
);

// STATE DEFINITIONS

localparam M_GREEN  = 2'd0;
localparam M_YELLOW = 2'd1;
localparam S_GREEN  = 2'd2;
localparam S_YELLOW = 2'd3;


// STATE FLIPFLOPS

reg [1:0] state, next_state;



// INTERNAL SENSE REGISTER AND COUNTER 
reg       sense_reg;
reg[2:0]  cnt      ;


// NEXT STATE COMBINATIONAL LOGIC

always @(*) begin
  case(state)
     M_GREEN : next_state = (cnt==3'd4)?(sense_reg? M_YELLOW : M_GREEN):  M_GREEN;
     M_YELLOW: next_state = (cnt==3'd3)?                      S_GREEN  : M_YELLOW;
     S_GREEN : next_state = (cnt==3'd4)?                      S_YELLOW :  S_GREEN;
     S_YELLOW: next_state = (cnt==3'd3)?                      M_GREEN  : S_YELLOW;

    default  : next_state = M_GREEN;
  endcase
end

// STATE TRANSTITION LOGIC


always @(posedge clk) begin
  if(rst) begin
     state <= M_GREEN;
     cnt   <=  3'd0;
     sense_reg <= 0;
  end

  else   begin
    state  <= next_state;
    case(state) 
      M_GREEN: begin
        if(cnt==3'd4) cnt       <= 0;
        else          cnt       <= cnt + 1;
        sense_reg <= sense_reg | sensor;
        
      end

      M_YELLOW: begin
        if(cnt==3'd3) cnt <= 0;
        else cnt <= cnt + 1;
      end

      S_GREEN : begin
         if(cnt==3'd4) cnt <= 0;
         else          cnt <= cnt + 1;
         sense_reg         <= 0;
      end

      S_YELLOW: begin
        if(cnt==3'd3)  cnt <=0;
        else           cnt <= cnt + 1;
      end

      default : cnt <= 0;
    endcase
  end
end


// OUTPUT LOGIC

assign mr = (state == S_GREEN )||(state == S_YELLOW);
assign my = (state == M_YELLOW);
assign mg = (state == M_GREEN );
assign sr = (state == M_GREEN )||(state == M_YELLOW);
assign sy = (state == S_YELLOW);
assign sg = (state == S_GREEN );

endmodule
