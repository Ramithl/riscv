module proc (
    input clk,
    input resetn
);


    reg [31:0] PC = '0;
    wire [31:0] nextPC;
    reg [31:0] instr;
    reg [31:0] MEM [0:255];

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

    integer L0_ = 8;
    initial begin
        ADD(x1,x0,x0);
        ADDI(x2,x0,32);
        Label(L0_);
        ADDI(x1,x1,1);
        BNE(x1, x2, LabelRef(L0_));
        EBREAK();
        endASM();
    end


    // State Machine
    typedef enum logic [1:0] {
        FETCH_INSTR,
        FETCH_REGS,
        EXECUTE
    } state_t;

    state_t state;

    // Registers
    reg [31:0] regBank [0:31];
    reg [31:0] rs1;
    reg [31:0] rs2;

    initial begin
        integer     i;
        for(i=0; i<32; ++i) begin
        regBank[i] = 0;
        end
    end

    // Write Back Signals
    wire        writeBackEn;
    wire [31:0] writeBackData;

    // Branching
    reg branchEn;


    // Component IOs
    // Decoder
    wire [31:0] dec_i_instruction;
    wire dec_o_isALUreg;
    wire dec_o_isALUimm;
    wire dec_o_isBranch;
    wire dec_o_isJALR  ;
    wire dec_o_isJAL   ;
    wire dec_o_isAUIPC ;
    wire dec_o_isLUI   ;
    wire dec_o_isLoad  ;
    wire dec_o_isStore ;
    wire dec_o_isSYSTEM;
    wire [31:0] dec_o_Uimm;
    wire [31:0] dec_o_Iimm;
    wire [31:0] dec_o_Simm;
    wire [31:0] dec_o_Bimm;
    wire [31:0] dec_o_Jimm;
    wire [4:0]  dec_o_rs1Id, dec_o_rs2Id, dec_o_rdId;
    wire [2:0]  dec_o_funct3;
    wire [6:0]  dec_o_funct7;

    // ALU
    wire [31:0] alu_i_aluIn1;     
    wire [31:0] alu_i_aluIn2;     
    wire [2:0]  alu_i_func3;      
    wire [6:0]  alu_i_func7;      
    wire        alu_i_addOrSub;   
    wire [4:0]  alu_i_shiftAmount;
    wire [31:0] alu_o_aluOut;     
    

    // MAIN BlOCK
    always @(posedge clk) begin

        if (!resetn) begin
            PC <= '0;
            state <= FETCH_INSTR;
            instr <= 32'h0000_0000;
            rs1 <= regBank[0];
            rs2 <= regBank[0];
        end else begin

            // State Machine (START)
            case(state) 

                FETCH_INSTR: 
                begin
                    instr <= MEM[PC[31:2]];
                    state <= FETCH_REGS;
                end



                FETCH_REGS: 
                begin
                    rs1 <= regBank[dec_o_rs1Id];
                    rs2 <= regBank[dec_o_rs2Id];
                    state <= EXECUTE;
                end



                EXECUTE: 
                begin
                    if (!dec_o_isSYSTEM) begin
                        PC <= nextPC;
                    end
                    state <= FETCH_INSTR;
                end

            endcase
            // State Machine (END)



            // Register Writeback
            if (writeBackEn && dec_o_rdId != 0) begin
                regBank[dec_o_rdId] <= writeBackData;
            end
        end 
    end

    // CON-CURRENT ASSIGNMENTS
    // Decoder
    assign dec_i_instruction = instr;

    // Branching
    always @(*) begin
        case (dec_o_funct3)
            3'b000: branchEn = (rs1 == rs2);                      // BEQ                                  
            3'b001: branchEn = (rs1 != rs2);                      // BNE                
            3'b100: branchEn = ($signed(rs1) < $signed(rs2));     // BLT                                 
            3'b101: branchEn = ($signed(rs1) >= $signed(rs2));    // BGE                                  
            3'b110: branchEn = (rs1 < rs2);                       // BLTU        
            3'b111: branchEn = (rs1 >= rs2);                      // BGEU                 
            default: branchEn = 1'b0;
        endcase
    end

    // Next PC (for Jumps)
    assign nextPC = (dec_o_isBranch && branchEn)    ?   PC + dec_o_Bimm:
                    dec_o_isJAL                     ?   PC + dec_o_Jimm : 
                    dec_o_isJALR                    ?   rs1 + dec_o_Iimm : 
                                                        PC + 4;

    // ALU
    assign alu_i_aluIn1 = rs1;
    assign alu_i_aluIn2 = dec_o_isALUreg ? rs2 : dec_o_Iimm;
    assign alu_i_addOrSub = instr[5]; // 0: Sub,   1: Add
    assign alu_i_func3 = dec_o_funct3;
    assign alu_i_func7 = dec_o_funct7;
    assign alu_i_shiftAmount = dec_o_isALUreg ? rs2[4:0] : instr[24:20];


    // Register write back
    assign writeBackData =  (dec_o_isJAL || dec_o_isJALR)   ?   (PC + 4) : 
                            (dec_o_isLUI)                   ?   dec_o_Uimm :
                            (dec_o_isAUIPC)                 ?   (PC + dec_o_Uimm) :
                                                                alu_o_aluOut;

                                                                
    assign writeBackEn = (state == EXECUTE && (dec_o_isALUreg || dec_o_isALUimm || dec_o_isJAL || dec_o_isJALR));

    // COMPONENT INSTANTIATION
    // Decoder
    decoder i_decoder(
        .instruction (dec_i_instruction ),
        .Uimm        (dec_o_Uimm        ),
        .Iimm        (dec_o_Iimm        ),
        .Simm        (dec_o_Simm        ),
        .Bimm        (dec_o_Bimm        ),
        .Jimm        (dec_o_Jimm        ),
        .isALUreg    (dec_o_isALUreg    ),
        .isALUimm    (dec_o_isALUimm    ),
        .isBranch    (dec_o_isBranch    ),
        .isJAL       (dec_o_isJAL       ),
        .isJALR      (dec_o_isJALR      ),
        .isAUIPC     (dec_o_isAUIPC     ),
        .isLUI       (dec_o_isLUI       ),
        .isLoad      (dec_o_isLoad      ),
        .isStore     (dec_o_isStore     ),
        .isSYSTEM    (dec_o_isSYSTEM    ),
        .rs1Id       (dec_o_rs1Id       ),
        .rs2Id       (dec_o_rs2Id       ),
        .rdId        (dec_o_rdId        ),
        .funct3      (dec_o_funct3      ),
        .funct7      (dec_o_funct7      )
    );

    alu i_alu(
        .aluIn1      (alu_i_aluIn1      ),
        .aluIn2      (alu_i_aluIn2      ),
        .func3       (alu_i_func3       ),
        .func7       (alu_i_func7       ),
        .addOrSub    (alu_i_addOrSub    ),
        .shiftAmount (alu_i_shiftAmount ),
        .aluOut      (alu_o_aluOut      )
    );
    
    

endmodule
