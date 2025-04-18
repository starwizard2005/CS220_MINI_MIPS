`timescale 1ns / 1ps

module Register_File(
    input [4:0] Read1,      // First read register address
    input [4:0] Read2,      // Second read register address
    input [4:0] WriteReg,   // Write register address
    input [31:0] WriteData, // Data to write
    input RegWrite,         // Control signal for write
    output [31:0] Data1,    // First read data output
    output [31:0] Data2,    // Second read data output
    input rst,             // Reset signal
    input clk              // Clock signal
);

    // Register file (32 x 32-bit registers)
    reg [31:0] registers [0:31];
    integer i;

    // Initialize registers on reset
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            for (i = 0; i < 32; i = i + 1) begin
                registers[i] <= 32'b0;
            end
        end
        else if (RegWrite && WriteReg != 0) begin // R0 is always 0
            registers[WriteReg] <= WriteData;
        end
    end

    // Asynchronous read
    assign Data1 = (Read1 == 0) ? 32'b0 : registers[Read1];
    assign Data2 = (Read2 == 0) ? 32'b0 : registers[Read2];

endmodule

// Floating Point Register File
module FP_Register_File(
    input [4:0] Read1,      // First read register address
    input [4:0] Read2,      // Second read register address
    input [4:0] WriteReg,   // Write register address
    input [31:0] WriteData, // Data to write
    input RegWrite,         // Control signal for write
    output [31:0] Data1,    // First read data output
    output [31:0] Data2,    // Second read data output
    input rst,             // Reset signal
    input clk              // Clock signal
);

    // Register file (32 x 32-bit floating point registers)
    reg [31:0] fp_registers [0:31];
    integer i;

    // Initialize registers on reset
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            for (i = 0; i < 32; i = i + 1) begin
                fp_registers[i] <= 32'b0;
            end
        end
        else if (RegWrite) begin
            fp_registers[WriteReg] <= WriteData;
        end
    end

    // Asynchronous read
    assign Data1 = fp_registers[Read1];
    assign Data2 = fp_registers[Read2];

endmodule
