// fsm_i2c_start_stop.v
// Problem Description: I2C Master Controller (Write/Read capable)

module i2cmaster (
    input wire clk,
    input wire rst,
    input wire [7:0] tx_data,
    output     [7:0] rx_data,
    input            start_cmd,
    output reg       done, // Made reg to assign in always block
    inout            sda,
    output           scl
);

// DEFINE STATES 
localparam IDLE        = 3'd0;
localparam START       = 3'd1;
localparam TX_DATA     = 3'd2;
localparam RX_DATA     = 3'd3;
localparam TX_ACK      = 3'd4;
localparam RX_ACK      = 3'd5;
localparam STOP        = 3'd6;

// STATE REGISTERS
reg [2:0] state, next_state;

// 1. STATE MEMORY (SEQUENTIAL)
always @(posedge clk) begin
    if (rst) state <= IDLE;
    else     state <= next_state;
end

// 2. NEXT STATE LOGIC (COMBINATIONAL)
always @(*) begin
  next_state = state;
  case(state)
     IDLE:     next_state = start_cmd ? START : IDLE;
     
     START:    next_state = bit_done ? TX_DATA : START; // Defaulting to Write for this example
     
     // Write Path: Send Data -> Wait for Slave ACK
     TX_DATA:  next_state = byte_done ? RX_ACK : TX_DATA; 
     
     // Read Path: Recv Data -> Send Master ACK
     RX_DATA:  next_state = byte_done ? TX_ACK : RX_DATA;
     
     // Master sends ACK (after Read) -> Stop
     TX_ACK:   next_state = bit_done ? STOP : TX_ACK;
     
     // Slave sends ACK (after Write) -> Stop
     RX_ACK:   next_state = bit_done ? STOP : RX_ACK;
     
     STOP:     next_state = bit_done ? IDLE : STOP;

     default:  next_state = IDLE;
  endcase
end

// 3. OUTPUT CONTROL LOGIC (The signals that drive your Datapath)
// We define these as reg here so we can assign them in the combinational block
reg load_reg;
reg drive_reg;
reg drive_zero;
reg shift_en;
reg rx_en;
reg scl_en;
reg cnt_en;
reg cnt_clr;
reg cnt_bit_en;
reg cnt_bit_clr;

always @(*) begin
    // Defaults to prevent latches
    load_reg    = 0;
    drive_reg   = 0;
    drive_zero  = 0;
    shift_en    = 0;
    rx_en       = 0;
    scl_en      = 0;
    cnt_en      = 0;
    cnt_clr     = 0;
    cnt_bit_en  = 0;
    cnt_bit_clr = 0;
    done        = 0;

    case(state)
        IDLE: begin
            if (start_cmd) begin
                load_reg = 1;     // Load data when we get the command
                cnt_clr = 1;      // Reset bit timer
                cnt_bit_clr = 1;  // Reset byte timer
            end
        end

        START: begin
            cnt_en = 1;
            drive_zero = 1;       // SDA Low, SCL High (scl_en=0) = START Condition
        end

        TX_DATA: begin
            cnt_en = 1;
            scl_en = 1;           // Toggle SCL
            drive_reg = 1;        // Drive SDA from Register
            shift_en = 1;         // Enable Shifting
            cnt_bit_en = 1;       // Count bits (0..7)
        end

        RX_DATA: begin
            cnt_en = 1;
            scl_en = 1;
            rx_en = 1;            // Enable Sampling
            cnt_bit_en = 1;
        end

        TX_ACK: begin
            cnt_en = 1;
            scl_en = 1;
            drive_zero = 1;       // Master drives 0 (ACK)
        end

        RX_ACK: begin
            cnt_en = 1;
            scl_en = 1;
            // drive nothing (Wait for Slave to ACK)
        end

        STOP: begin
            cnt_en = 1;
            // STOP Condition: SCL High, SDA Low -> High
            // We drive 0 for the first half (count < 2), then release
            if (count < 2) drive_zero = 1; 
            else           drive_zero = 0; // Release to Float High
            
            if (bit_done) done = 1;
        end
    endcase
end


// ==========================================
// DATA PATH (Your Logic)
// ==========================================

// REGISTER
reg [7:0] master_reg;

// TRANSMITTING & RECEIVING DATA
always @(posedge clk) begin
  if(rst) 
      master_reg <= 0;
  else if(load_reg) 
      master_reg <= tx_data;
  else if(shift_en && bit_done) 
      master_reg <= {master_reg[6:0], 1'b0};
  else if(rx_en && (count == 2)) 
      master_reg <= {master_reg[6:0], sda};
end

assign rx_data = master_reg;

// SDA DRIVING LOGIC
wire bit_to_send;
// Logic: If driving from reg, take MSB. If driving zero (Start/Ack), take 0. Else 1.
assign bit_to_send = (drive_reg) ? master_reg[7] : (drive_zero ? 0 : 1);

// Open Drain Buffer
assign sda = (bit_to_send == 0) ? 1'b0 : 1'bz;

// SCL GENERATOR
// 4 cycles per bit: Low (0,1), High (2,3)
reg bit_done;
reg [2:0] count;

always @(posedge clk) begin
    if(rst || cnt_clr || (count == 3)) 
        count <= 0;
    else if(cnt_en) 
        count <= count + 1;
end

always @(*) begin
    bit_done = (count == 3) ? 1 : 0;
end

// SCL DRIVER
// If scl_en is 1, toggle based on count. If 0, hold High.
always @(posedge clk) begin
    if(rst || (!scl_en)) 
        scl <= 1;
    else if(scl_en) 
        scl <= (count >= 2); // Low for 0,1. High for 2,3.
end

// BYTE DONE TIMER
reg byte_done;
reg [2:0] count_bit;

always @(posedge clk) begin
    if(rst || cnt_bit_clr) 
        count_bit <= 0;
    else if(cnt_bit_en && bit_done) 
        count_bit <= count_bit + 1;
end

always @(*) begin
  byte_done = (count_bit == 7) && (count == 3);
end

endmodule