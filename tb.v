`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 05.02.2026 23:51:49
// Design Name: 
// Module Name: tb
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


`timescale 1ns/1ps

module pipeline_reg_tb;

    parameter DATA_WIDTH = 8;

    reg                  clk;
    reg                  rst;

    reg                  in_valid;
    wire                 in_ready;
    reg  [DATA_WIDTH-1:0] in_data;

    wire                 out_valid;
    reg                  out_ready;
    wire [DATA_WIDTH-1:0] out_data;

    
    pipeline_reg #(
        .DATA_WIDTH(DATA_WIDTH)
    ) dut (
        .clk(clk),
        .rst(rst),
        .in_valid(in_valid),
        .in_ready(in_ready),
        .in_data(in_data),
        .out_valid(out_valid),
        .out_ready(out_ready),
        .out_data(out_data)
    );

    
    always #5 clk = ~clk;

    task send_data(input [DATA_WIDTH-1:0] data);
    begin
        @(posedge clk);
        in_valid <= 1'b1;
        in_data  <= data;
        while (!in_ready)
            @(posedge clk);
        @(posedge clk);
        in_valid <= 1'b0;
    end
    endtask

    task receive_data(input [DATA_WIDTH-1:0] expected);
    begin
        out_ready <= 1'b1;
        while (!out_valid)
            @(posedge clk);
        if (out_data !== expected) begin
            $stop;
        end else begin
            $display("Received correct data: %0h", out_data);
        end
        @(posedge clk);
        out_ready <= 1'b0;
    end
    endtask

    initial begin
        
        clk       = 0;
        rst     = 0;
        in_valid  = 0;
        in_data   = 0;
        out_ready = 0;

        
        #20;
        rst = 1;
        $display("Reset released" );

        $display("Case 1: Normal transfer");
        send_data(8'hA1);
        receive_data(8'hA1);

        $display("Case 2: Downstream backpressure");
        out_ready = 0;
        send_data(8'hB2);

        #30;out_ready = 1;
        receive_data(8'hB2);

        
        $display("Case 3: Hold data during stall");
        out_ready = 0;
        send_data(8'hC3);

        #30;
        if (out_data !== 8'hC3) begin
            $display("ERROR: Data changed during stall");
            $stop;
        end else begin
            $display("Data held correctly during stall");
        end

        out_ready = 1;
        receive_data(8'hC3);

        $display("Case 4: Simultaneous input/output");
        out_ready = 1;
        send_data(8'hD4);
        receive_data(8'hD4);

        $display("Case 5: Multiple sequential transfers");
        send_data(8'h11);
        receive_data(8'h11);

        send_data(8'h22);
        receive_data(8'h22);

        send_data(8'h33);
        receive_data(8'h33);

        $display("ALL TESTS PASSED");
        $stop;
    end

endmodule

