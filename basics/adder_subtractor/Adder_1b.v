`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/30/2025 07:34:19 PM
// Design Name: 
// Module Name: Adder_1b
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


module Adder_1b(
    input A,
    input B,
    input Cin,
    output Sum,
    output Cout
    );
    
    
    assign Sum=A^B^Cin;
    assign Cout=(A&B)|(B&Cin)|(Cin&A);
endmodule
