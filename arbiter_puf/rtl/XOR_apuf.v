`timescale 1ns / 1ps
`include "defined.vh"

module xor_puf (
    input  Clk,
    input  [`C_LENGTH-1:0] Challenge,
    output [`C_LENGTH-1:0] Response
);

    // Each APUF produces C_LENGTH-bit response
    wire [`C_LENGTH-1:0] puf_resp [`N_XOR-1:0];

    // ==============================
    // Instantiate APUFs
    // ==============================
    genvar i;
    generate
        for (i = 0; i < `N_XOR; i = i + 1) begin : PUF_ARRAY
            (* dont_touch = "true" *)
            puf APUF_INST (
                .Clk(Clk),
                .Challenge(Challenge),
                .Response(puf_resp[i])
            );
        end
    endgenerate

    // ==============================
    // XOR Logic / Direct Output
    // ==============================
    generate
        if (`N_XOR == 1) begin : NO_XOR
            // Direct pass-through (no XOR needed)
            assign Response = puf_resp[0];
        end else begin : XOR_LOGIC
            integer j;
            reg [`C_LENGTH-1:0] xor_result;

            always @(*) begin
                xor_result = {`C_LENGTH{1'b0}};
                for (j = 0; j < `N_XOR; j = j + 1) begin
                    xor_result = xor_result ^ puf_resp[j]; // bitwise XOR
                end
            end

            assign Response = xor_result;
        end
    endgenerate

endmodule