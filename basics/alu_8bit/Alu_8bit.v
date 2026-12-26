`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/30/2025 09:59:20 PM
// Design Name: 
// Module Name: Alu_8bit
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


module Alu_8bit(
    input [7:0] A,
    input [7:0] B,
    input [3:0]operation,
    output [7:0] result,
    output Cout
    );
    
    reg [7:0]alu_out;
    wire [8:0]carry;
    assign result=alu_out;
    assign carry={1'b0,A}+{1'b0,B};
    assign Cout=carry[8];
    
    always @ (*)
    begin
        case (operation)
            // Arithmatic operation
            4'b0000: alu_out=A+B;
            4'b0001: alu_out=A-B;
            4'b0010: alu_out=A*B;
            4'b0011: alu_out=A/B;
            //Bitwise operation
            4'b0100: alu_out=A<<1;
            4'b0101: alu_out=A>>1;
            4'b0110: alu_out=B<<1;//logic shift left
            4'b0111: alu_out=B>>1;//logic shift right
            // Logical operation
            4'b1000: alu_out=A&B;
            4'b1001: alu_out=A|B;
            4'b1010: alu_out=A^B;
            4'b1011: alu_out=~(A&B);
            4'b1100: alu_out=~(A|B);
            4'b1101: alu_out=~(A^B);
            // Comparison operations
            4'b1110: alu_out=(A>B) ? 1'b0:1'b1;
            4'b1111: alu_out=(A==B) ? 1'b0:1'b1;
            default: alu_out=8'bxxxx_xxxx;
        endcase
    end
        
endmodule
