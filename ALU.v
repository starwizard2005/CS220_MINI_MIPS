`timescale 1ns / 1ps

module ALU(
    input [31:0] A,          // First operand
    input [31:0] B,          // Second operand
    input [3:0] ALUControl,  // Control signal
    output reg [31:0] Result,// ALU result
    output Zero,             // Zero flag for branch
    output reg GT,           // Greater than flag
    output reg LT,           // Less than flag
    output reg [31:0] Hi,    // High result for multiplication
    output reg [31:0] Lo     // Low result for multiplication
);

    // ALU Control codes
    parameter ALU_AND  = 4'b0000;
    parameter ALU_OR   = 4'b0001;
    parameter ALU_ADD  = 4'b0010;
    parameter ALU_SUB  = 4'b0110;
    parameter ALU_SLT  = 4'b0111;
    parameter ALU_NOR  = 4'b1100;
    parameter ALU_XOR  = 4'b1101;
    parameter ALU_SLL  = 4'b1000;
    parameter ALU_SRL  = 4'b1001;
    parameter ALU_SRA  = 4'b1010;
    parameter ALU_SEQ  = 4'b1011;
    parameter ALU_MUL  = 4'b1110;

    // Temporary variables for multiplication
    reg [63:0] mult_result;
    reg [63:0] madd_result;

    // Zero flag
    assign Zero = (Result == 32'b0);

    always @(*) begin
        // Default values
        Result = 32'b0;
        Hi = 32'b0;
        Lo = 32'b0;
        GT = 1'b0;
        LT = 1'b0;
        
        case(ALUControl)
            ALU_AND: Result = A & B;
            ALU_OR:  Result = A | B;
            ALU_ADD: Result = A + B;
            ALU_SUB: begin
                Result = A - B;
                GT = ($signed(A) > $signed(B));
                LT = ($signed(A) < $signed(B));
            end
            ALU_SLT: Result = ($signed(A) < $signed(B)) ? 32'b1 : 32'b0;
            ALU_NOR: Result = ~(A | B);
            ALU_XOR: Result = A ^ B;
            ALU_SLL: Result = B << A[4:0];
            ALU_SRL: Result = B >> A[4:0];
            ALU_SRA: Result = $signed(B) >>> A[4:0];
            ALU_SEQ: Result = (A == B) ? 32'b1 : 32'b0;
            ALU_MUL: begin
                mult_result = $signed(A) * $signed(B);
                Hi = mult_result[63:32];
                Lo = mult_result[31:0];
                Result = Lo;
            end
            default: Result = 32'b0;
        endcase
    end

endmodule
