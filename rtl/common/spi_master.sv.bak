`timescale 1ns/1ps

module spi_master (
    input  logic clk,
    input  logic rst_n,
    input  logic start,
    input  logic [7:0] tx_data,
    input  logic [7:0] clk_div,
    input  logic cpol,
    input  logic cpha,
    input  logic miso,

    output logic [7:0] rx_data,
    output logic busy,
    output logic done,

    output logic sclk,
    output logic mosi,
    output logic cs_n
);

    logic [7:0] tx_shift, rx_shift;
    logic [7:0] count;
    logic [4:0] edge_count;
    logic sample_edge;

    // SPI mode 0: sample on leading edge.
    // SPI mode 3: sample on leading edge as well,
    // with idle clock high.
    assign sample_edge = cpha ? edge_count[0] : ~edge_count[0];

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            tx_shift <= 0;
            rx_shift <= 0;
            rx_data <= 0;
            count <= 0;
            edge_count <= 0;
            busy <= 0;
            done <= 0;
            sclk <= 0;
            mosi <= 0;
            cs_n <= 1;
        end else begin
            done <= 0;

            if (start && !busy) begin
                tx_shift <= tx_data;
                rx_shift <= 0;
                count <= 0;
                edge_count <= 0;
                busy <= 1;
                sclk <= cpol;
                cs_n <= 0;
                mosi <= tx_data[7];
            end else if (busy) begin
                if (count >= clk_div) begin
                    count <= 0;
                    sclk <= ~sclk;

                    if (sample_edge)
                        rx_shift <= {rx_shift[6:0], miso};

                    if (!sample_edge) begin
                        tx_shift <= {tx_shift[6:0], 1'b0};
                        mosi <= tx_shift[6];
                    end

                    if (edge_count == 15) begin
                        busy <= 0;
                        done <= 1;
                        cs_n <= 1;
                        sclk <= cpol;

                        if (sample_edge)
                            rx_data <= {rx_shift[6:0], miso};
                        else
                            rx_data <= rx_shift;
                    end

                    edge_count <= edge_count + 1'b1;
                end else begin
                    count <= count + 1'b1;
                end
            end
        end
    end
endmodule
