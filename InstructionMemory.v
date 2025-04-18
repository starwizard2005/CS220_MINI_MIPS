`timescale 1ns / 1ps

module InstructionMemory #(
    parameter ADDR_WIDTH = 10,
    parameter WORD_WIDTH = 32
)(
    input [ADDR_WIDTH-1:0] address,     // Address to read from
    input [WORD_WIDTH-1:0] write_data,  // Data to write
    input write_enable,                 // Write enable signal
    input clk,                         // Clock signal
    output reg [WORD_WIDTH-1:0] read_data // Data read from memory
);

    // Memory array
    reg [WORD_WIDTH-1:0] memory [0:(2**ADDR_WIDTH)-1];

    // Initialize memory
    initial begin
        integer i;
        for (i = 0; i < 2**ADDR_WIDTH; i = i + 1) begin
            memory[i] = 32'b0;
        end
    end

    // Write operation
    always @(posedge clk) begin
        if (write_enable) begin
            memory[address] <= write_data;
        end
    end

    // Read operation (asynchronous)
    always @(*) begin
        read_data = memory[address];
    end

endmodule
