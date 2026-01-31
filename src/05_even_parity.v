// EVEN PARITY DETECTOR :: WE ARE CHECKING IF THE TOTAL NUMBER OF 1'S RECEIVED IS EVEN

module fsmfive (
    input wire clk,
    input wire rst,
    input wire in ,
    output   even
    
);

    // STATE DEFINITIONS

    localparam EVEN = 1'd0;
    localparam  ODD = 1'd1;


    // STATE REGISTER DECLARATION
    
    reg state, next_state;

    // NEXT STATE COMBINATIONAL LOGIC

    always @(*) begin
      case(state)
         EVEN: next_state = in?  ODD: EVEN;
         ODD : next_state = in? EVEN: ODD;
      endcase
    end
    // STATE TRANSITION LOGIC

    always @(posedge clk) begin
      if(rst) state <= EVEN;
      else      state <= next_state;
    end


    assign even = (state == EVEN);

endmodule
