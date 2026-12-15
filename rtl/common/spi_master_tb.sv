`timescale 1ns/1ps

module spi_master_tb (
    input logic clk, rst_n, start,
    input logic [7:0] tx_data, clk_div,
    input logic cpol, cpha, miso,
    output logic [7:0] rx_data,
    output logic busy, done, sclk, mosi, cs_n
);
    spi_master u_dut (
        .clk(clk), .rst_n(rst_n), .start(start),
        .tx_data(tx_data), .clk_div(clk_div),
        .cpol(cpol), .cpha(cpha), .miso(miso),
        .rx_data(rx_data), .busy(busy), .done(done),
        .sclk(sclk), .mosi(mosi), .cs_n(cs_n)
    );
endmodule
