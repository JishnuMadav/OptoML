`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 05.02.2026 23:41:06
// Design Name: 
// Module Name: pipeline_reg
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


module pipeline_reg #(
    parameter DATA_WIDTH = 8
)(
    input                  clk,
    input                  rst,
    input                  in_valid,
    output                 in_ready,
    input  [DATA_WIDTH-1:0] in_data,
    output                 out_valid,
    input                  out_ready,
    output [DATA_WIDTH-1:0] out_data
);

    reg                  full;
    reg [DATA_WIDTH-1:0] data_reg;

    
    assign in_ready  = ~full;
    assign out_valid = full;
    assign out_data  = data_reg;

    always @(posedge clk or negedge rst) begin
    if (!rst) begin
        full     <= 1'b0;
        data_reg <= {DATA_WIDTH{1'b0}};
    end else begin
        case ({in_valid && in_ready, out_valid && out_ready})
            2'b10: begin
                // input only
                data_reg <= in_data;
                full     <= 1'b1;
            end
            2'b01: begin
                // output only
                full <= 1'b0;
            end
            2'b11: begin
                // simultaneous input & output
                data_reg <= in_data;
                full     <= 1'b1;
            end
            default: begin
                // no change
                full <= full;
            end
        endcase
    end
end


endmodule
