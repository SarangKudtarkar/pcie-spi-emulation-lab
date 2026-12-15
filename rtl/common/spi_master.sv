`timescale 1ns/1ps

module spi_master (
    input logic clk, rst_n, start,
    input logic [7:0] tx_data, clk_div,
    input logic cpol, cpha, miso,
    output logic [7:0] rx_data,
    output logic busy, done,
    output logic sclk, mosi, cs_n
);

    logic [7:0] tx_shift, rx_shift;
    logic [7:0] divider_count;
    logic [4:0] edge_count;
    logic leading_edge;

    assign leading_edge = ~edge_count[0];

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            tx_shift <= 0;
            rx_shift <= 0;
            rx_data <= 0;
            divider_count <= 0;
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
                divider_count <= 0;
                edge_count <= 0;
                busy <= 1;
                sclk <= cpol;
                cs_n <= 0;
                mosi <= cpha ? 0 : tx_data[7];
            end else if (busy) begin
                if (divider_count >= clk_div) begin
                    divider_count <= 0;
                    sclk <= ~sclk;

                    if (!cpha) begin
                        if (leading_edge)
                            rx_shift <= {rx_shift[6:0], miso};
                        else begin
                            tx_shift <= {tx_shift[6:0], 1'b0};
                            mosi <= tx_shift[6];
                        end
                    end else begin
                        if (leading_edge) begin
                            mosi <= tx_shift[7];
                            tx_shift <= {tx_shift[6:0], 1'b0};
                        end else
                            rx_shift <= {rx_shift[6:0], miso};
                    end

                    if (edge_count == 15) begin
                        busy <= 0;
                        done <= 1;
                        cs_n <= 1;
                        sclk <= cpol;
                        if (cpha || leading_edge)
                            rx_data <= {rx_shift[6:0], miso};
                        else
                            rx_data <= rx_shift;
                    end

                    edge_count <= edge_count + 1'b1;
                end else
                    divider_count <= divider_count + 1'b1;
            end
        end
    end
endmodule
