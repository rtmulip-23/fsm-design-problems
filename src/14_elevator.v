// ELEVATOR CONTROLLER (3 FLOORS FSM) - DESGIN A MOORE FSM FOR A SIMPLE 3 FLOOR ELEVATOR CONTROLLER . 
// CONDITIONS:: REQUESTS ARE ONLY OBSERVED ONLY IN IDLE MODE:
// 
module fsmfourteen (
    input wire clk,
    input wire rst,
    input wire req1,
    input wire req2,
    input wire req3,
    input wire door_closed,


    output move_up,
    output move_down,
    output door_open

);


// DEFINE THE STATES

localparam IDLE     =  2'd0;
localparam MOVEUP   =  2'd1;
localparam MOVEDOWN =  2'd2;
localparam OPEN     =  2'd3;


// DEFINE STATE REGISTERS/FLOPS

reg [1:0] state, next_state;


// DEFINE DATA PATH REGISTERS

reg [1:0] current_floor;
reg [1:0] request_regis;
reg [1:0] door_timer   ;
reg [1:0] floor_timer  ; // I AM ASSUMING THE FLOOR TRAVEL TAKES 2 CLOCK CYLCES FOR NOW THIS CAN BE SCALABLE

// NEXT STATE COMBINATIONAL LOGIC

always @(*) begin
  
  case(state)

   IDLE: begin
  
     if     (request_regis==0)                       next_state =   IDLE  ;
     else if(door_closed) begin
     
     if((request_regis>current_floor))              next_state =   MOVEUP;
     else if((request_regis<current_floor))         next_state = MOVEDOWN;
     else                                           next_state = OPEN    ;
     end

   end
   MOVEUP:   next_state = ((request_regis==current_floor)&&(floor_timer==2'd2)?OPEN:MOVEUP  );
   MOVEDOWN: next_state = ((request_regis==current_floor)&&(floor_timer==2'd2)?OPEN:MOVEDOWN);
   OPEN:     next_state = ((door_timer==2'd2)                                 ?IDLE:OPEN    );

  default: next_state = IDLE;
  endcase
end


// STATE TRANSITION LOGIC

always @(posedge clk) begin
  if(reset) state <= IDLE;
  else      state <= next_state;
end


// DATA PATH LOGIC

always @(posedge clk) begin
  if(reset) begin
    current_floor <= 1;
    request_regis <= 0;
    door_timer    <= 0;
    floor_timer   <= 0;
  end

  else      begin
    if(state!=next_state) begin
      door_timer <= 0;
      floor_timer<= 0;
    end
    case(state) 
       IDLE: begin
        door_timer                   <= 0;
        request_regis                <= 0;
        if(req1)       request_regis <= 1;
        else if(req2)  request_regis <= 2;
        else if(req3)  request_regis <= 3;
        else           request_regis <= 0;
       end

       MOVEUP  : begin
        if(floor_timer==2'd2) current_floor <= current_floor + 1; 
        else                  floor_timer   <= floor_timer   + 1;
       end
       MOVEDOWN: begin
        if(floor_timer==2'd2) current_floor <= current_floor - 1;
        else                  floor_timer   <= floor_timer   + 1;
       end

       OPEN    : door_timer    <= door_timer + 1   ;
    endcase
  end
end


// OUTPUT COMBINATIONAL LOGIC

assign move_up    = (state == MOVEUP  );
assign move_down  = (state == MOVEDOWN);
assign door_open  = (state == OPEN    );


endmodule
