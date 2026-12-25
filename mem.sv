module mem (
    input clk,
    inout [31:0] raddr,
    output reg [31:0] rddata,
    input rstrb
);

    // Memory initialization
    reg [31:0] MEM [0:255];

    // <---- Assembly Code Goes Here --->
    `include "riscv_assembly.v"
   
//    initial begin
//       PC = 0;
//       ADD(x0,x0,x0);
//       ADD(x1,x0,x0);
//       ADDI(x1,x1,1);
//       ADDI(x1,x1,1);
//       ADDI(x1,x1,1);
//       ADDI(x1,x1,1);
//       ADD(x2,x1,x0);
//       ADD(x3,x1,x2);
//       SRLI(x3,x3,3);
//       SLLI(x3,x3,31);
//       SRAI(x3,x3,5);
//       SRLI(x1,x3,26);
//       EBREAK();
//    end

    // integer L0_=4;
    // initial begin
    //     ADD(x1,x0,x0);
    //     Label(L0_);
    //     ADDI(x1,x1,1);
    //     JAL(x0,LabelRef(L0_));
    //     EBREAK();
    //     endASM();
    // end

    // integer L0_ = 8;
    // initial begin
    //     ADD(x1,x0,x0);
    //     ADDI(x2,x0,32);
    //     Label(L0_);
    //     ADDI(x1,x1,1);
    //     BNE(x1, x2, LabelRef(L0_));
    //     EBREAK();
    //     endASM();
    // end

    // Add numbers from 1 to 10
    initial begin
        ADDI(x1, x0, 1);     // Counter = 1
        ADDI(x2, x0, 0);     // Sum = 0
        ADDI(x3, x0, 11);    // Loop limit

        // Loop
        ADD(x2, x2, x1);     // Sum += counter
        ADDI(x1, x1, 1);     // Counter++
        BNE(x1, x3, -8);     // Jump back two instructions

        SW(x2, x0, 256);     // Store sum into MEM[64]
        LW(x4, x0, 256);     // Load sum into x4

        EBREAK();
    end


    // Main clocked block
    always @(posedge clk) begin
        if (rstrb) begin
            rddata <= MEM[raddr];
        end
    end
    
endmodule