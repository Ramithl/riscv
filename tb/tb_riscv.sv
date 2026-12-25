`timescale 1ns/1ps

module tb;

    reg clk = 0;
    reg resetn = 0;

    initial begin
        #0 clk = 1;
        forever #5 clk = ~clk;
    end

    proc dut (
        .clk(clk),
        .resetn(resetn)
    );

    wire [31:0] x0 = dut.regBank[0];
    wire [31:0] x1 = dut.regBank[1];
    wire [31:0] x2 = dut.regBank[2];
    wire [31:0] x3 = dut.regBank[3];
    wire [31:0] x4 = dut.regBank[4];

    initial begin
        $dumpfile("wave.vcd");
        $dumpvars(0, tb);

        // Dump Mem Array
        for (int i = 0; i < 256; i++)
            $dumpvars(0, dut.MEM[i]);

        #50 resetn = 1;
        #5000 $finish(0);
    end

    

endmodule