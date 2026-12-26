`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/30/2025 08:02:09 PM
// Design Name: 
// Module Name: tb_adder_subtractor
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


module tb_adder_subtractor(

    );
    
    reg [3:0] A;
    reg [3:0] B;
    reg sel;
    wire [3:0] Dout;
    wire Carry_Borrow;
    
    adder_substractor dut(
        .A(A),
        .B(B),
        .sel(sel),
        .Dout(Dout),
        .Carry_Borrow(Carry_Borrow)
    );
    
    
    initial begin
        $monitor("A=%d, B=%d, sel=%b, Dout=%d, Carry_Borrow=%b", A, B, sel, Dout, Carry_Borrow);
        A = 4'b1111;
        B = 4'b1111;
        sel = 1'b1;
        #20;
        A = 4'b1011;
        B = 4'b1100;
        sel = 1'b1;
        #20;
        A = 4'b0101;
        B = 4'b1011;
        sel = 1'b1;
        #20;
        A = 4'b1010;
        B = 4'b0101;
        sel = 1'b0;
        #20;
        A = 4'b1111;
        B = 4'b1000;
        sel = 1'b0;
        #20;
        A = 4'b1010;
        B = 4'b1101;
        sel = 1'b0;
        #20;
        $finish;
    end
endmodule
