module uart_64bit_echo #
(
    parameter CLKS_PER_BIT = 1085
)
(
    input  wire sysclk,
    input  wire reset,     // <-- ADD RESET
    input  wire Rx,
    output wire Tx
);

    // ---------------- RX wires ----------------
    wire        rx_dv;
    wire [7:0]  rx_byte;

    // ---------------- TX wires ----------------
    reg         tx_dv;
    reg  [7:0]  tx_byte;
    wire        tx_active;
    wire        tx_done;

    // ---------------- 64-bit buffer ----------------
    reg [63:0] data_buf;
    reg [2:0]  byte_cnt;
    reg        sending;

    // ---------------- UART RX ----------------
    uart_rx #(
        .CLKS_PER_BIT(CLKS_PER_BIT)
    ) uart_rx_inst (
        .i_Clock(sysclk),
        .i_Rx_Serial(Rx),
        .o_Rx_DV(rx_dv),
        .o_Rx_Byte(rx_byte)
    );

    // ---------------- UART TX ----------------
    uart_tx #(
        .CLKS_PER_BIT(CLKS_PER_BIT)
    ) uart_tx_inst (
        .i_Clock(sysclk),
        .i_Tx_DV(tx_dv),
        .i_Tx_Byte(tx_byte),
        .o_Tx_Active(tx_active),
        .o_Tx_Serial(Tx),   // <-- CONNECT TO TOP OUTPUT
        .o_Tx_Done(tx_done)
    );

    // ---------------- Control Logic ----------------
    /*always @(posedge sysclk) begin
        if (reset) begin
            data_buf <= 64'd0;
            byte_cnt <= 3'd0;
            sending  <= 1'b0;
            tx_dv    <= 1'b0;
        end else begin
            tx_dv <= 1'b0;

            // Receive 8 bytes
            if (rx_dv && !sending) begin
                data_buf <= {data_buf[55:0], rx_byte};
                byte_cnt <= byte_cnt + 1'b1;

                if (byte_cnt == 3'd7) begin
                    sending  <= 1'b1;
                    byte_cnt <= 3'd0;
                end
            end

            // Transmit 8 bytes
            if (sending && !tx_active) begin
                tx_byte <= data_buf[63:56];
                data_buf <= {data_buf[55:0], 8'd0};
                tx_dv <= 1'b1;
                byte_cnt <= byte_cnt + 1'b1;

                if (byte_cnt == 3'd7) begin
                    sending  <= 1'b0;
                    byte_cnt <= 3'd0;
                end
            end
        end
    end*/
    reg [31:0] cnt;

always @(posedge sysclk) begin
    if (reset) begin
        cnt   <= 0;
        tx_dv <= 0;
    end else begin
        tx_dv <= 0;
        cnt <= cnt + 1;

        if (cnt == 32'd125_000_000) begin  // ~1 second @125MHz
            cnt <= 0;
            tx_byte <= 8'h55;   // 0x55 pattern
            tx_dv   <= 1'b1;
        end
    end
end


endmodule
