`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 04/14/2025 04:09:20 PM
// Design Name: 
// Module Name: processor_top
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

module processor_top(
    input clk, rst,
    input [31:0] instr, data,
    input [9:0] instr_addr, data_addr,
    input ins_we, data_we,
    output [31:0] processor_out,
    output done
);

    // Internal wires for datapath
    wire [31:0] PC_next, PC_plus_4;
    wire [31:0] branch_target, jump_target;
    wire [31:0] reg_write_data;
    wire [31:0] reg_read_data1, reg_read_data2;
    wire [31:0] sign_extended_imm;
    wire [31:0] zero_extended_imm;
    wire [31:0] alu_input2;
    wire [31:0] alu_result;
    wire [31:0] mem_read_data;
    wire zero_flag, gt_flag, lt_flag;
    wire branch_taken;
    
    // Floating point related wires
    wire [31:0] fp_reg_read_data1, fp_reg_read_data2;
    wire [31:0] fp_write_data;
    wire fp_cc;
    
    // HI/LO registers
    reg [31:0] hi, lo;
    reg [9:0] data_read_addr, data_write_addr;
    
    // Control signals
    wire [3:0] alu_control;
    wire [2:0] fp_control;
    wire [1:0] reg_dst;
    wire branch, mem_read, mem_to_reg, mem_write;
    wire [1:0] alu_src;
    wire reg_write, jump;
    wire unsigned_op;
    wire hi_lo_write;
    wire fp_to_reg;
    wire reg_to_fp;
    wire fp_reg_write;

    // Program Counter
    reg [31:0] PC;
    always @(posedge clk or posedge rst) begin
        if (rst)
            PC <= 32'b0;
        else
            PC <= PC_next;
    end

    // PC update logic - single cycle means we update PC only after instruction completes
    assign PC_plus_4 = PC + 32'd4;
    assign branch_target = PC_plus_4 + {sign_extended_imm[29:0], 2'b00};
    assign jump_target = {PC_plus_4[31:28], instr[25:0], 2'b00};
    
    // PC next value selection
    assign PC_next = (jump) ? jump_target :
                    (branch & zero_flag) ? branch_target :
                    PC_plus_4;

    // Control unit
    control control_unit(
        .opcode(instr[31:26]),
        .funct(instr[5:0]),
        .ALU_Con(alu_control),
        .FP_Con(fp_control),
        .RegDsT(reg_dst),
        .Branch(branch),
        .MemRead(mem_read),
        .MemtoReg(mem_to_reg),
        .MemWrite(mem_write),
        .ALUSrc(alu_src),
        .RegWrite(reg_write),
        .Jump(jump),
        .UnsignedOp(unsigned_op),
        .HiLoWrite(hi_lo_write),
        .FPtoReg(fp_to_reg),
        .RegtoFP(reg_to_fp),
        .Done(done)
    );

    // Register file control
    assign write_reg_addr = (reg_dst == 2'b10) ? 5'd31 :
                           (reg_dst == 2'b01) ? instr[15:11] :
                           instr[20:16];

    // Sign/Zero extension
    assign sign_extended_imm = {{16{instr[15]}}, instr[15:0]};
    assign zero_extended_imm = {16'b0, instr[15:0]};

    // ALU input selection
    assign alu_input2 = (alu_src == 2'b10) ? {27'b0, instr[10:6]} :
                       (alu_src == 2'b01) ? reg_read_data2 :
                       (alu_src == 2'b11) ? zero_extended_imm :
                       sign_extended_imm;

    // Register file
    Register_File regs(
        .Read1(instr[25:21]),
        .Read2(instr[20:16]),
        .WriteReg(write_reg_addr),
        .WriteData(reg_write_data),
        .RegWrite(reg_write),
        .Data1(reg_read_data1),
        .Data2(reg_read_data2),
        .rst(rst),
        .clk(clk)
    );

    // Floating point register file
    FP_Register_File fp_regs(
        .Read1(instr[15:11]),
        .Read2(instr[20:16]),
        .WriteReg(instr[10:6]),
        .WriteData(fp_write_data),
        .RegWrite(fp_reg_write),
        .Data1(fp_reg_read_data1),
        .Data2(fp_reg_read_data2),
        .rst(rst),
        .clk(clk)
    );

    // ALU
    ALU alu(
        .A(reg_read_data1),
        .B(alu_input2),
        .ALUControl(alu_control),
        .Result(alu_result),
        .Zero(zero_flag),
        .GT(gt_flag),
        .LT(lt_flag),
        .Hi(hi),
        .Lo(lo)
    );

    // Memory address control
    always @(*) begin
        if (rst) begin
            data_write_addr <= data_addr;
            data_read_addr <= data_addr;
        end else begin
            data_write_addr <= alu_result[9:0];
            data_read_addr <= alu_result[9:0];
        end
    end

    // Memory control
    assign mem_we = (rst) ? data_we : mem_write;
    assign data_write = (rst) ? data : reg_read_data2;

    // Write back multiplexer
    assign reg_write_data = (mem_to_reg) ? processor_out :
                           (reg_dst == 2'b10) ? PC_plus_4 :
                           (fp_to_reg) ? fp_reg_read_data1 :
                           alu_result;

    // Floating point unit
    FPU fpu(
        .fp_in1(fp_reg_read_data1),
        .fp_in2(fp_reg_read_data2),
        .fp_control(fp_control),
        .fp_result(fp_write_data),
        .cc(fp_cc)
    );

    // HI/LO registers update
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            hi <= 32'b0;
            lo <= 32'b0;
        end
        else if (hi_lo_write) begin
            if (unsigned_op) begin
                {hi, lo} <= {hi, lo} + $unsigned(reg_read_data1) * $unsigned(reg_read_data2);
            end
            else begin
                {hi, lo} <= {hi, lo} + $signed(reg_read_data1) * $signed(reg_read_data2);
            end
        end
    end

    // Status signals
    assign done = 1'b1;  // In single cycle, instruction always completes in one cycle

endmodule
