`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/30/2025 07:48:47 PM
// Design Name: 
// Module Name: adder_substractor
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


module adder_substractor(
    input [3:0] A,
    input [3:0] B,
    input sel,
    output [3:0] Dout,
    output Carry_Borrow
    );
    
    wire [2:0]c;
    wire [3:0]l;
    
    assign l[0]=B[0]^sel;
    assign l[1]=B[1]^sel;
    assign l[2]=B[2]^sel;
    assign l[3]=B[3]^sel;
    Adder_1b uut1(A[0],l[0],sel,Dout[0],c[0]);
    Adder_1b uut2(A[1],l[1],c[0],Dout[1],c[1]);
    Adder_1b uut3(A[2],l[2],c[1],Dout[2],c[2]);
    Adder_1b uut4(A[3],l[3],c[2],Dout[3],Carry_Borrow);
    
endmodule
