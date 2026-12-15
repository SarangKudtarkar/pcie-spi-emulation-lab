`timescale 1ns/1ps

// FPGA-side interface for Shrike Lite.
//
// MCU SPI pin mapping:
// RP2040 GPIO2 -> FPGA SCLK
// RP2040 GPIO1 -> FPGA SS_N
// RP2040 GPIO3 -> FPGA MOSI
// RP2040 GPIO0 <- FPGA MISO
//
// Command protocol:
// Byte 0 = command
// Byte 1 = register address
// Byte 2 = data
//
// 0x01 = write register
// 0x02 = read register
//
// This first bridge is intentionally a small SPI command receiver.
// The command is latched at SS_N rising edge. Extend with CDC-safe
// handshake before increasing the MCU SPI clock.

module shrike_top (
    input  logic mcu_sclk,
    input  logic mcu_ss_n,
    input  logic mcu_mosi,
    output logic mcu_miso,

    input  logic fpga_clk,
    input  logic fpga_rst_n,

    output logic spi_sclk,
    output logic spi_mosi,
    output logic spi_cs_n,
    output logic fpga_led
);

    logic [23:0] shift_reg;
    logic [23:0] command_reg;
    logic [4:0] bit_count;
    logic command_valid;

    logic req, wr_en;
    logic [7:0] addr;
    logic [31:0] wdata, rdata;
    logic ready, irq;

    logic miso_loopback;

    assign mcu_miso = 1'b0;
    assign fpga_led = irq;

    always_ff @(posedge mcu_sclk or posedge mcu_ss_n) begin
        if (mcu_ss_n) begin
            bit_count <= 0;
            shift_reg <= 0;
        end else begin
            shift_reg <= {shift_reg[22:0],mcu_mosi};
            bit_count <= bit_count + 1'b1;
        end
    end

    always_ff @(posedge mcu_ss_n or negedge fpga_rst_n) begin
        if (!fpga_rst_n) begin
            command_reg <= 0;
            command_valid <= 0;
        end else begin
            command_valid <= 1;
            command_reg <= shift_reg;
        end
    end

    // Synchronize the received command into the FPGA clock domain.
    logic valid_meta, valid_sync, valid_seen;

    always_ff @(posedge fpga_clk or negedge fpga_rst_n) begin
        if (!fpga_rst_n) begin
            valid_meta <= 0;
            valid_sync <= 0;
            valid_seen <= 0;
            req <= 0;
            wr_en <= 0;
            addr <= 0;
            wdata <= 0;
        end else begin
            valid_meta <= command_valid;
            valid_sync <= valid_meta;
            req <= 0;
            wr_en <= 0;

            if (valid_sync && !valid_seen) begin
                valid_seen <= 1;
                if (command_reg[23:16] == 8'h01) begin
                    req <= 1;
                    wr_en <= 1;
                    addr <= command_reg[15:8];
                    wdata <= {24'b0,command_reg[7:0]};
                end
            end

            if (!valid_sync)
                valid_seen <= 0;
        end
    end

    spi_registers u_regs (
        .clk(fpga_clk),
        .rst_n(fpga_rst_n),
        .req(req),
        .wr_en(wr_en),
        .addr(addr),
        .wdata(wdata),
        .rdata(rdata),
        .ready(ready),
        .miso(1'b0),
        .mosi(spi_mosi),
        .sclk(spi_sclk),
        .cs_n(spi_cs_n),
        .irq(irq)
    );

endmodule
