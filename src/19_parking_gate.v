
// fsmnineteen.v - Verilog module
// CAR PARKING GATE CONTROLLER OR METRO ENTRANCE 
module fsmnineteen (
    input wire clk,
    input wire rst,
    input wire car_present,
    input wire payment_ok,
    input wire car_passed,

    output     show_payment,
    output     gate_cmd
);

// DEFINE STATES

localparam IDLE = 2'd0;
localparam CAR_WAITING = 2'd1;
localparam CAR_PASSING = 2'd2;


// DEFINE STATE FLIPFLOPS

reg [1:0] state, next_state;

// DATAPATH COUNTER

reg [2:0] cnt; // LETS KEEP IT OPEN FOR 7 CYCLES

// NEXT STATE COMBINATIONAL LOGIC

always @(*) begin
  
  case(state)
    IDLE:        next_state = (car_present)? CAR_WAITING      : IDLE;
    CAR_WAITING: next_state = (payment_ok) ? CAR_PASSING      : (car_present? CAR_WAITING : IDLE);
    CAR_PASSING: next_state = (car_passed)? IDLE : (cnt==3'd6?IDLE:CAR_PASSING);

    default: next_state = IDLE;
  endcase

end


// STATE TRANSITION

always @(posedge clk) begin
  if(rst) state <= IDLE;
  else    state <= next_state;
end


// DATA PATH

always @(posedge clk) begin
  if(rst)  cnt <= 0;
  else if((state==CAR_WAITING)&&(next_state==CAR_PASSING)) cnt <= 0;
  else  if ((state==CAR_PASSING)&&(cnt!=3'd7)) cnt <= cnt + 1;
end

// OUTPUT LOGIC

assign show_payment = (state == CAR_WAITING);
assign gate_cmd     = (state == CAR_PASSING);

    
endmodule

