// fsm21.v - Verilog module

// SIMPLE REQ - ACK HANDSHAKE FSM

// I AM ASSUMING BOTH REQUESTER AND RESPONDER ARE OUTSIDE FSM 

module fsm21 (
    input wire clk,
    input wire rst,
    input wire req,   // REQUEST SIGNAL FROM REQUESTER
    input wire done,  // DONE    SIGNAL FROM REQUESTER THAT REQUEST IS SATISFIED AND CAN GO FOR NEXT
    input wire ready, // RESPONDER READY SIGNAL
    output     ack    // ACKNOWLDEGEMENT FROM RESPONDER TO START THE PROCESS
);


// DEFINE THE STATES

localparam IDLE = 2'd0;
localparam REQ  = 2'd1;  // HERE WE ARE WAITING FOR RESPONDER TO BE READY TO ACKNOWLEDGE AFTER THE REQUEST IS MADE
localparam ACK  = 2'd2;  // HERE WE MAKE ACK HIGH FOR SINGLE CLOCK CYCLE
localparam WAIT = 2'd3;  // HERE WE WAIT FOR PROCESS TO FINISH BEFORE WE GO FOR NEXT REQUEST 



// DEFINING STATE FLOPS

reg [1:0] state, next_state;


// NEXT STATE COMBINATIONAL LOGIC

always @(*) begin
  case(state)

     IDLE:  next_state =   req? REQ : IDLE; 
     REQ :  next_state = ready? ACK : REQ ;
     ACK :  next_state =  WAIT;
     WAIT:  next_state = done ?  IDLE:WAIT;

    default: next_state = IDLE;
  endcase

end


// STATE TRANSITION

always @(posedge clk) begin
  if(rst) state <= IDLE;
  else    state <= next_state;
end




// OUTPUT COMBINATIONAL LOGIC

assign ack = (state == ACK);

endmodule
