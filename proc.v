module proc (
    input clk,
    input reset
);


    reg [31:0] PC;
    reg [31:0] instr;
    reg [31:0] MEM [0:255];

    // state machine
    localparam FETCH_INSTR = 0;
    localparam FETCH_REGS  = 1;
    localparam EXECUTE     = 2;
    reg[1:0] state = FETCH_INSTR;


    // MAIN BlOCK
    always @(posedge clk) begin

        // TODO: Add Reset
        




        // State Machine 
        case(state) 

            FETCH_INSTR: 
            begin
                instr <= MEM[PC];
                state <= FETCH_REGS;
            end



            FETCH_REGS: 
            begin
                rs1 <= regBank[rs1Id];
                rs2 <= regBank[rs2Id];
                state <= EXECUTE;
            end



            EXECUTE: 
            begin
                PC <= PC + 1;
                state <= FETCH_INSTR;
            end

        endcase



        // Register Writeback

    end

endmodule
