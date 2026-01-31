// fsmtwenty.v - Verilog module

// STREET LIGHT FSM

module fsmtwenty (
    input wire clk,
    input wire rst,
    input wire day,
    input wire nit,
    output      on
    
);

    // DEFINE THE STATES

    localparam OFF = 1'b0;
    localparam ON  = 1'b1;

    // STATE REGISTER DECLARATION
    
    reg state, next_state;

    reg [2:0] cnt; // CHECK FOR 5 CYCLES

    // NEXT STATE COMBINATIONAL LOGIC

    always @(*) begin
      case(state)
        OFF:  next_state = (nit&&(cnt==3'd4))? ON : OFF;
        ON :  next_state = (day&&(cnt==3'd4))? OFF: ON ;
    default:  next_state = OFF;
      endcase
    end


    // STATE TRANSITION LOGIC

    always @(posedge clk) begin
      if(rst) state <= OFF;
      else    state <= next_state;
    end

    // DATA PATH LOGIC

    always @(posedge clk) begin
      if(rst) cnt <= 0;
      else if (day&&(state==ON)) begin
        cnt <= cnt + 1;
      end
      else if(nit&&(state==OFF)) begin
        cnt <= cnt + 1;
      end
      else cnt <= 0;
    end

    assign on = (state == ON);
endmodule