`timescale 1ns/1ps

module spi_registers (
    input logic clk,
    input logic rst_n,

    input logic req,
    input logic wr_en,
    input logic [7:0] addr,
    input logic [31:0] wdata,
    output logic [31:0] rdata,
    output logic ready,

    input logic miso,
    output logic mosi,
    output logic sclk,
    output logic cs_n,
    output logic irq
);

    localparam CONTROL = 8'h00;
    localparam STATUS  = 8'h04;
    localparam CLKDIV  = 8'h08;
    localparam TXDATA  = 8'h0C;
    localparam RXDATA  = 8'h10;
    localparam COMMAND = 8'h14;
    localparam IRQREG  = 8'h18;

    logic [7:0] clk_div, tx_data, rx_data, spi_rx_data;
    logic cpol, cpha;
    logic spi_start, spi_busy, spi_done;
    logic done_status, irq_enable, irq_status;

    assign ready = req;
    assign irq = irq_status & irq_enable;

    spi_master u_spi (
        .clk(clk),
        .rst_n(rst_n),
        .start(spi_start),
        .tx_data(tx_data),
        .clk_div(clk_div),
        .cpol(cpol),
        .cpha(cpha),
        .miso(miso),
        .rx_data(spi_rx_data),
        .busy(spi_busy),
        .done(spi_done),
        .sclk(sclk),
        .mosi(mosi),
        .cs_n(cs_n)
    );

    always_comb begin
        case (addr)
            CONTROL: rdata = {30'b0,cpha,cpol};
            STATUS:  rdata = {30'b0,done_status,spi_busy};
            CLKDIV:  rdata = {24'b0,clk_div};
            TXDATA:  rdata = {24'b0,tx_data};
            RXDATA:  rdata = {24'b0,rx_data};
            IRQREG:  rdata = {30'b0,irq_enable,irq_status};
            default: rdata = 32'hDEADBEEF;
        endcase
    end

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            clk_div <= 8'd2;
            tx_data <= 0;
            rx_data <= 0;
            cpol <= 0;
            cpha <= 0;
            spi_start <= 0;
            done_status <= 0;
            irq_enable <= 0;
            irq_status <= 0;
        end else begin
            spi_start <= 0;

            if (spi_done) begin
                rx_data <= spi_rx_data;
                done_status <= 1;
                irq_status <= 1;
            end

            if (req && wr_en) begin
                case (addr)
                    CONTROL: begin
                        cpol <= wdata[0];
                        cpha <= wdata[1];
                    end
                    CLKDIV: clk_div <= wdata[7:0];
                    TXDATA: tx_data <= wdata[7:0];
                    COMMAND: begin
                        if (wdata[0] && !spi_busy) begin
                            spi_start <= 1;
                            done_status <= 0;
                            irq_status <= 0;
                        end
                    end
                    IRQREG: begin
                        irq_enable <= wdata[1];
                        if (wdata[0])
                            irq_status <= 0;
                    end
                    default: ;
                endcase
            end
        end
    end
endmodule
