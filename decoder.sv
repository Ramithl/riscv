module decoder(
    input  logic [31:0] instruction,
    output logic [31:0] Uimm, Iimm, Simm, Bimm, Jimm,
    output logic isALUreg, isALUimm, isBranch ,isJAL, isJALR, isAUIPC, isLUI, isLoad, isStore, isSYSTEM,
    output logic [4:0] rs1Id, rs2Id, rdId,
    output logic [2:0] funct3,
    output logic [6:0] funct7
);

    
    // 7-bits
    assign isALUreg = (instruction[6:0] == 7'b0110011); // rd <- rs1 OP rs2
    assign isALUimm = (instruction[6:0] == 7'b0010011); // rd <- rs1 OP Iimm
    assign isBranch = (instruction[6:0] == 7'b1100011); // if(rs1 OP rs2) PC <- PC+Bimm
    assign isJALR   = (instruction[6:0] == 7'b1100111); // rd <- PC+4; PC<-rs1+Iimm
    assign isJAL    = (instruction[6:0] == 7'b1101111); // rd <- PC+4; PC<-PC+Jimm
    assign isAUIPC  = (instruction[6:0] == 7'b0010111); // rd <- PC + Uimm
    assign isLUI    = (instruction[6:0] == 7'b0010111); // rd <- Uimm
    assign isLoad   = (instruction[6:0] == 7'b0000011); // rd <- mem[rs1+Iimm]
    assign isStore  = (instruction[6:0] == 7'b0100011); // mem[rs1+Simm] <- rs2
    assign isSYSTEM = (instruction[6:0] == 7'b1110011); // special

    // Immediate Values Decoding
    // 32-bits
    assign Uimm = {    instruction[31],   instruction[30:12], {12{1'b0}}};
    assign Iimm = {{21{instruction[31]}}, instruction[30:20]  };
    assign Simm = {{21{instruction[31]}}, instruction[30:25],  instruction[11:07] };
    assign Bimm = {{20{instruction[31]}}, instruction[7],      instruction[30:25], instruction[11:08], 1'b0};
    assign Jimm = {{12{instruction[31]}}, instruction[19:12],  instruction[20],    instruction[30:21], 1'b0};

    // Reg Ids
    assign rs1Id = instruction[19:15];
    assign rs2Id = instruction[24:20];
    assign rdId  = instruction[11:7];

    // Function
    assign funct3 = instruction[14:12];
    assign funct7 = instruction[31:25];

    
    

endmodule
