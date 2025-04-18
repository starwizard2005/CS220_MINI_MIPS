`timescale 1ns / 1ps

module control(
    input [5:0] opcode,
    input [5:0] funct,
    output reg [3:0] ALU_Con,      // ALU Operation control
    output reg [2:0] FP_Con,       // FPU Operation control
    output reg [1:0] RegDsT,       // Register destination selection
    output reg Branch,             // Branch control
    output reg [1:0] BranchType,   // Type of branch comparison
    output reg MemRead,            // Memory read control
    output reg MemtoReg,           // Memory to register routing
    output reg MemWrite,           // Memory write control
    output reg [1:0] ALUSrc,       // ALU source selection
    output reg RegWrite,           // Register write control
    output reg Jump,               // Jump control
    output reg UnsignedOp,         // Unsigned operation flag
    output reg HiLoWrite,          // HI/LO register write control
    output reg FPtoReg,            // FP to register transfer
    output reg RegtoFP,            // Register to FP transfer
    output reg FP_RegWrite,        // FP register write enable
    output reg Done                // Completion signal
);

    // Opcode parameters
    parameter R_TYPE = 6'b000000;
    parameter LW     = 6'b100011;
    parameter SW     = 6'b101011;
    parameter BEQ    = 6'b000100;
    parameter BNE    = 6'b000101;
    parameter BGT    = 6'b000111;
    parameter BGTE   = 6'b001010;
    parameter BLE    = 6'b001011;
    parameter BLEQ   = 6'b001100;
    parameter BLEU   = 6'b001101;
    parameter BGTU   = 6'b001110;
    parameter J      = 6'b000010;
    parameter JAL    = 6'b000011;
    parameter ADDI   = 6'b001000;
    parameter ADDIU  = 6'b001001;
    parameter ANDI   = 6'b001100;
    parameter ORI    = 6'b001101;
    parameter XORI   = 6'b001110;
    parameter LUI    = 6'b001111;
    parameter FP_OP  = 6'b010001;

    // Function codes for R-type instructions
    parameter ADD    = 6'b100000;
    parameter SUB    = 6'b100010;
    parameter ADDU   = 6'b100001;
    parameter SUBU   = 6'b100011;
    parameter AND    = 6'b100100;
    parameter OR     = 6'b100101;
    parameter XOR    = 6'b100110;
    parameter NOR    = 6'b100111;
    parameter SLL    = 6'b000000;
    parameter SRL    = 6'b000010;
    parameter SRA    = 6'b000011;
    parameter SLT    = 6'b101010;
    parameter MADD   = 6'b000000;
    parameter MADDU  = 6'b000001;
    parameter MUL    = 6'b000010;
    parameter JR     = 6'b001000;
    parameter SEQ    = 6'b101011;

    // ALU Operations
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

    always @(*) begin
        // Default control values
        ALU_Con = 4'b0000;
        FP_Con = 3'b000;
        RegDsT = 2'b00;
        Branch = 1'b0;
        BranchType = 2'b00;
        MemRead = 1'b0;
        MemtoReg = 1'b0;
        MemWrite = 1'b0;
        ALUSrc = 2'b00;
        RegWrite = 1'b0;
        Jump = 1'b0;
        UnsignedOp = 1'b0;
        HiLoWrite = 1'b0;
        FPtoReg = 1'b0;
        RegtoFP = 1'b0;
        FP_RegWrite = 1'b0;
        Done = 1'b0;

        case(opcode)
            R_TYPE: begin
                case(funct)
                    ADD: begin
                        ALU_Con = ALU_ADD;
                        RegDsT = 2'b01;
                        RegWrite = 1'b1;
                        ALUSrc = 2'b01;
                    end
                    SUB: begin
                        ALU_Con = ALU_SUB;
                        RegDsT = 2'b01;
                        RegWrite = 1'b1;
                        ALUSrc = 2'b01;
                    end
                    ADDU: begin
                        ALU_Con = ALU_ADD;
                        RegDsT = 2'b01;
                        RegWrite = 1'b1;
                        ALUSrc = 2'b01;
                        UnsignedOp = 1'b1;
                    end
                    SUBU: begin
                        ALU_Con = ALU_SUB;
                        RegDsT = 2'b01;
                        RegWrite = 1'b1;
                        ALUSrc = 2'b01;
                        UnsignedOp = 1'b1;
                    end
                    AND: begin
                        ALU_Con = ALU_AND;
                        RegDsT = 2'b01;
                        RegWrite = 1'b1;
                        ALUSrc = 2'b01;
                    end
                    OR: begin
                        ALU_Con = ALU_OR;
                        RegDsT = 2'b01;
                        RegWrite = 1'b1;
                        ALUSrc = 2'b01;
                    end
                    XOR: begin
                        ALU_Con = ALU_XOR;
                        RegDsT = 2'b01;
                        RegWrite = 1'b1;
                        ALUSrc = 2'b01;
                    end
                    SLL, SRL, SRA: begin
                        ALU_Con = (funct == SLL) ? ALU_SLL :
                                 (funct == SRL) ? ALU_SRL : ALU_SRA;
                        RegDsT = 2'b01;
                        RegWrite = 1'b1;
                        ALUSrc = 2'b10;
                    end
                    MADD: begin
                        HiLoWrite = 1'b1;
                        UnsignedOp = 1'b0;
                    end
                    MADDU: begin
                        HiLoWrite = 1'b1;
                        UnsignedOp = 1'b1;
                    end
                    MUL: begin
                        ALU_Con = ALU_ADD;
                        RegDsT = 2'b01;
                        RegWrite = 1'b1;
                        HiLoWrite = 1'b1;
                    end
                    JR: begin
                        Jump = 1'b1;
                    end
                    SLT: begin
                        ALU_Con = ALU_SLT;
                        RegDsT = 2'b01;
                        RegWrite = 1'b1;
                        ALUSrc = 2'b01;
                    end
                endcase
            end

            // Memory Operations
            LW: begin
                ALU_Con = ALU_ADD;
                MemRead = 1'b1;
                RegWrite = 1'b1;
                ALUSrc = 2'b00;
                MemtoReg = 1'b1;
            end
            
            SW: begin
                ALU_Con = ALU_ADD;
                MemWrite = 1'b1;
                ALUSrc = 2'b00;
            end

            // Branch Operations
            BEQ: begin
                ALU_Con = ALU_SUB;
                Branch = 1'b1;
                BranchType = 2'b00;
                ALUSrc = 2'b01;
            end
            
            BNE: begin
                ALU_Con = ALU_SUB;
                Branch = 1'b1;
                BranchType = 2'b01;
                ALUSrc = 2'b01;
            end
            
            BGT, BGTU: begin
                ALU_Con = ALU_SUB;
                Branch = 1'b1;
                BranchType = 2'b10;
                ALUSrc = 2'b01;
                UnsignedOp = (opcode == BGTU);
            end
            
            BLE, BLEU: begin
                ALU_Con = ALU_SUB;
                Branch = 1'b1;
                BranchType = 2'b11;
                ALUSrc = 2'b01;
                UnsignedOp = (opcode == BLEU);
            end

            // Jump Operations
            J: begin
                Jump = 1'b1;
            end
            
            JAL: begin
                Jump = 1'b1;
                RegWrite = 1'b1;
                RegDsT = 2'b10;
            end

            // Immediate Operations
            ADDI: begin
                ALU_Con = ALU_ADD;
                RegWrite = 1'b1;
                ALUSrc = 2'b00;
            end
            
            ADDIU: begin
                ALU_Con = ALU_ADD;
                RegWrite = 1'b1;
                ALUSrc = 2'b00;
                UnsignedOp = 1'b1;
            end
            
            ANDI: begin
                ALU_Con = ALU_AND;
                RegWrite = 1'b1;
                ALUSrc = 2'b11;
            end
            
            ORI: begin
                ALU_Con = ALU_OR;
                RegWrite = 1'b1;
                ALUSrc = 2'b11;
            end
            
            XORI: begin
                ALU_Con = ALU_XOR;
                RegWrite = 1'b1;
                ALUSrc = 2'b11;
            end
            
            LUI: begin
                RegWrite = 1'b1;
                ALUSrc = 2'b11;
            end

            // Floating Point Operations
            FP_OP: begin
                case(funct)
                    6'b000000: begin // ADD.S
                        FP_Con = 3'b000;
                        FP_RegWrite = 1'b1;
                    end
                    6'b000001: begin // SUB.S
                        FP_Con = 3'b001;
                        FP_RegWrite = 1'b1;
                    end
                    6'b000010: begin // MUL.S
                        FP_Con = 3'b010;
                        FP_RegWrite = 1'b1;
                    end
                    6'b000101: begin // MOV.S
                        FP_Con = 3'b011;
                        FP_RegWrite = 1'b1;
                    end
                    6'b110000: begin // C.EQ.S
                        FP_Con = 3'b100;
                    end
                    6'b110001: begin // C.LT.S
                        FP_Con = 3'b101;
                    end
                    6'b110010: begin // C.LE.S
                        FP_Con = 3'b110;
                    end
                    6'b111000: begin // MFCL
                        FPtoReg = 1'b1;
                        RegWrite = 1'b1;
                    end
                    6'b111001: begin // MTCL
                        RegtoFP = 1'b1;
                        FP_RegWrite = 1'b1;
                    end
                endcase
            end

            default: begin
                Done = 1'b1;
            end
        endcase
    end

endmodule
