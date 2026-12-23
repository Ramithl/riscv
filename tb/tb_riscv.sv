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

    initial begin
        $dumpfile("wave.vcd");
        $dumpvars(0, tb);

        // Dump Mem Array
        for (int i = 0; i < 256; i++)
            $dumpvars(0, dut.MEM[i]);

        #50 resetn = 1;
        #500 $finish(0);
    end

    

endmodule