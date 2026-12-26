`timescale 1ns / 1ps

`include "defined.vh"

module tb_puf;

    // ---------------- Clock ----------------
    reg Clk = 0;
    always #5 Clk = ~Clk;   // 100 MHz

    // ---------------- DUT signals ----------------
    reg  [`C_LENGTH-1:0] Challenge;
    wire [`C_LENGTH-1:0] Response;

    // ---------------- Instantiate DUT ----------------
    puf DUT (
        .Clk(Clk),
        .Challenge(Challenge),
        .Response(Response)
    );

    // ---------------- Test sequence ----------------
    integer i;

    initial begin
        // Waveform dump
        $dumpfile("puf.vcd");
        $dumpvars(0, tb_puf);

        // Initial challenge
        Challenge = {`C_LENGTH{1'b0}};
        #50;

        // ---------------- Fixed patterns ----------------
        Challenge = {`C_LENGTH{1'b1}};
        #100;
        $display("All-1s challenge → Response = %h", Response);

        Challenge = 64'hAAAAAAAAAAAAAAAA;
        #100;
        $display("0xAA challenge → Response = %h", Response);

        Challenge = 64'h5555555555555555;
        #100;
        $display("0x55 challenge → Response = %h", Response);

        // ---------------- Random CRPs ----------------
        for (i = 0; i < 100; i = i + 1) begin
            Challenge = $random;
            #100;
            $display("Challenge = %h → Response = %h", Challenge, Response);
        end

        #200;
        $finish;
    end

endmodule
