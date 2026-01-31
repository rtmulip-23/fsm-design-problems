// fsm24.v - Verilog module


module spi_master (

  // CONTROL SIGNALS

  input wire clk,
  input wire rst_n,

  // SYSTEM INTERFACE


  input  start,
  input  [7:0] tx_data,
  output [7:0] rx_data,
  output       done,

  // SLAVE INTERFACE

  input  MISO,
  output MOSI,
  output SCLK,
  output CS_n

);

wire byte_done;


// DEFINE STATES

localparam IDLE     = 2'd0;
localparam SETUP    = 2'd1;
localparam TRANSFER = 2'd2;
localparam FINISH   = 2'd3;


// DEFINE STATE REGISTERS

reg [1:0] state, next_state;



// NEXT STATE LOGIC

always @(*) begin
  next_state = state;

  case(state)
     IDLE    : next_state = start?SETUP:IDLE;
     SETUP   : next_state = TRANSFER;
     TRANSFER: next_state = byte_done?FINISH:TRANSFER;
     FINISH  : next_state = IDLE;
     default : next_state = IDLE;
  endcase
end


// STATE TRANSITION

always@(posedge clk) begin
  if(!rst_n) state <= IDLE;
  else       state <= next_state;
end



// DEFINE CONTROL SIGNALS

reg cs_assert, load_en, run_en, done_sig;


// CONTROL FSM
always @(*) begin
  cs_assert = 0;
  load_en   = 0;
  run_en    = 0;
  done_sig  = 0;

  case(state)
     SETUP   : begin
      cs_assert = 1;
      load_en   = 1;
     end
     TRANSFER: begin
      cs_assert = 1;
      run_en    = 1;
     end
     FINISH  : begin
      cs_assert = 1;
      done_sig  = 1;
     end
  endcase
end


//// DATAPATH 

// SCLK GENERATOR

reg SCLK;
reg SCLK_prev;

wire sclk_rise;
wire sclk_fall;

reg [2:0] count_clk;

always @(posedge clk) begin
  if(!rst_n) begin
    SCLK <= 0;
    SCLK_prev <=0;
    count_clk <= 0;
  end

  else begin
    if(load_en) begin
      SCLK <= 0;
      SCLK_prev <= SCLK;
      count_clk <= 0;
    end

    else if(run_en) begin
      SCLK_prev <= SCLK;
      count_clk <= count_clk + 1;
      if(count_clk==4) begin
        SCLK <= ~SCLK;
        count_clk <= 0;
      end
    end
  end
end


assign sclk_rise = ~SCLK_prev & SCLK;
assign sclk_fall = ~SCLK      & SCLK_prev;



// BIT COUNTER

reg [2:0] count_bit;

always @(posedge clk) begin
  if(!rst_n) count_bit <= 0;
  else if(load_en) count_bit <= 0;
  else if(run_en && sclk_fall ) count_bit <= count_bit + 1; 
end

assign byte_done = (count_bit==3'd7)&&sclk_fall;


// SHIFT REGISTERS

reg [7:0] tx_reg;
reg [7:0] rx_reg;

always @(posedge clk) begin
  if(!rst_n) begin
    tx_reg <= 0;
    rx_reg <= 0;
  end

  else if(load_en) begin
    tx_reg <= tx_data;
    rx_reg <= 0;
  end
  else if(run_en ) begin
    if(sclk_fall)       tx_reg <= {tx_reg[6:0], 0};
    else if(sclk_rise)  rx_reg <= {rx_reg[6:0], MISO};
  end
end

assign MOSI = tx_reg[7];

assign rx_data = rx_reg;
assign CS_n = ~cs_assert;
assign done = done_sig;


endmodule
