`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 10/03/2022 10:09:25 PM
// Design Name: 
// Module Name: controller
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////

`include "defined.vh"

module controller(
        input Clk,
        input Rx,
        output Tx
    );
    
    reg rst = 1;
    
    // UART registers and wires -BEGIN
    reg [`C_LENGTH-1 : 0]tx_data;
    wire [7:0]tx_output;
    
    reg tx_valid = 0;
    wire tx_active;
    reg prev_tx_active = 0;
    wire tx_ready;
    
    reg [`C_LENGTH-1 : 0] rx_data;
    wire [7:0] rx_input;
    
    wire rx_valid;
    reg prev_rx_valid = 0;
    reg rx_ready = 1;
    
    reg [2:0]in_byte_count = 0;
    reg [2:0]out_byte_count = 0;
    // UART registers and wires -END
    
    assign tx_output = tx_data[7:0];
    
    uart_rx URX(Clk, Rx, rx_valid, rx_input);
    uart_tx UTX(Clk, tx_valid, tx_output, tx_active, Tx, tx_ready);
    
    // Arbiter PUF -BEGIN
    reg [`C_LENGTH-1 : 0]challenge;
    wire [`C_LENGTH-1 : 0]response;
    reg [20:0]response_count;
    
    reg preset = 0;
    reg puf_clk = 0;
    
    puf APUF0(puf_clk, challenge, response);
    // Arbiter PUF -END
    
    always @ (posedge Clk) begin
        if (rst) begin
            rst <= 0;
            tx_valid <= 1;
        end
        
        // Load data in a byte from the rx when rx valid goes high
        if (~prev_rx_valid && rx_valid) begin
            rx_data <= (rx_data << 8) | rx_input;
            in_byte_count <= in_byte_count + 1;
            
            // After a couple of shifting bytes, data transmitted to the PUF
            if (in_byte_count == 7) begin
                challenge <= (rx_data << 8) | rx_input;
                
                response_count <= 0;
                preset <= 1;
                puf_clk <= 0;
            end
        end
        
        prev_rx_valid <= rx_valid;
        
        // Send bytes over bytes until all of the data is transmitted
        if (prev_tx_active && ~tx_active) begin
            tx_data <= tx_data >> 8;
            out_byte_count <= out_byte_count - 1;
            
            // Stop transmitting after sending all data
            if (out_byte_count == 0) begin
                tx_valid <= 0;
            end
        end
        
        prev_tx_active <= tx_active;
        
        if (preset) begin
            response_count <= response_count + 1;
            
            if (response_count == 16'hFFFF) begin
                response_count <= 0;
                
                puf_clk <= 1;
                preset <= 0;
            end
        end
        
        // Process while the PUF is working on the response
        if (puf_clk) begin
            response_count <= response_count + 1;
            
            if (response_count == 16'hFFFF) begin
                tx_data <= response;
                puf_clk <= 0;
                out_byte_count <= 7;
                tx_valid <= 1;
            end
        end
    end
    
endmodule
