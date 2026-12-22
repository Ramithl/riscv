module alu (
    input logic [31:0] aluIn1,
    input logic [31:0] aluIn2,
    input logic [2:0] func3,
    input logic [6:0] func7,

    input logic addOrSub, //from instruction word
    
    input logic [4:0] shiftAmount,

    output logic [31:0] aluOut
);

    always @(*) begin
        case (func3)
            3'b000: aluOut = (func7[5] & addOrSub) ? (aluIn1-aluIn2) : (aluIn1 + aluIn2);
            3'b001: aluOut = aluIn1 << shiftAmount;
            3'b010: aluOut = ($signed(aluIn1) < $signed(aluIn2));
            3'b011: aluOut = (aluIn1 < aluIn2);
            3'b100: aluOut = (aluIn1 ^ aluIn2);
            3'b101: aluOut = func7[5] ? ($signed(aluIn1) >>> shiftAmount) : (aluIn1 >> shiftAmount);
            3'b110: aluOut = (aluIn1 | aluIn2);
            3'b111: aluOut = (aluIn1 & aluIn2);
        endcase
    end

endmodule
