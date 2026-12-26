`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/30/2025 10:28:19 PM
// Design Name: 
// Module Name: tb_Alu_8bit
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


module tb_Alu_8bit(

    );
    
    reg [7:0] A;
    reg [7:0] B;
    reg [3:0]operation;
    wire [7:0] result;
    wire Cout;
    
    Alu_8bit uut(
        .A(A),
        .B(B),
        .operation(operation),
        .result(result),
        .Cout(Cout)
        );
        
    initial begin
    $monitor("A=%b, B=%b, operation=%b, result=%b, Cout=%b", A,B,operation,result,Cout);
    A=8'b10101010;
    B=8'b11001100;
    operation=4'b0000;
    #1000 $finish;
    end
    
    always begin
        A = $random; // Generate random value for operand A
        B = $random; // Generate random value for operand B
        operation = $random; // Generate random value for operation
        #50; 
        end
    
endmodule
