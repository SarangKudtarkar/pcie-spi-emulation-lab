`timescale 1ns/1ps

module soc_sim_top (
    input logic clk,
    input logic rst_n,
    input logic req,
    input logic wr_en,
    input logic [7:0] addr,
    input logic [31:0] wdata,
    output logic [31:0] rdata,
    output logic ready,
    output logic sclk,
    output logic mosi,
    output logic cs_n,
    output logic irq
);

    logic miso;
    logic [7:0] peripheral_response;
    logic [2:0] bit_index;

    assign miso = cs_n ? 1'b0 : peripheral_response[7-bit_index];

    always_ff @(negedge sclk or posedge cs_n) begin
        if (cs_n)
            bit_index <= 0;
        else if (bit_index < 7)
            bit_index <= bit_index + 1'b1;
    end

    initial peripheral_response = 8'hA6;

    spi_registers u_regs (
        .clk(clk),
        .rst_n(rst_n),
        .req(req),
        .wr_en(wr_en),
        .addr(addr),
        .wdata(wdata),
        .rdata(rdata),
        .ready(ready),
        .miso(miso),
        .mosi(mosi),
        .sclk(sclk),
        .cs_n(cs_n),
        .irq(irq)
    );
endmodule
