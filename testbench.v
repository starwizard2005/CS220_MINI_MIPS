`timescale 1ns / 1ps

module testbench();
    reg clk, rst;
    reg [31:0] instr, data;
    reg [9:0] instr_addr, data_addr;
    reg ins_we, data_we;
    wire [31:0] processor_out;
    wire done;

    // Instantiate processor
    processor_top uut(
        .clk(clk),
        .rst(rst),
        .instr(instr),
        .data(data),
        .instr_addr(instr_addr),
        .data_addr(data_addr),
        .ins_we(ins_we),
        .data_we(data_we),
        .processor_out(processor_out),
        .done(done)
    );

    // Clock generation - slower clock for single cycle
    initial begin
        clk = 0;
        forever #10 clk = ~clk;  // 20ns clock period to ensure completion
    end

    // Test stimulus
    initial begin
        // Initialize
        rst = 1;
        instr = 32'h0;
        data = 32'h0;
        instr_addr = 10'h0;
        data_addr = 10'h0;
        ins_we = 0;
        data_we = 0;
        #20 rst = 0;

        // Wait for instruction to complete
        #20;

        // Test R-type arithmetic
        // add $1, $2, $3
        instr = 32'h00430820;
        wait(done); #20;  // Wait for instruction to complete

        // Test I-type arithmetic
        // addi $4, $1, 100
        instr = 32'h20240064;
        wait(done); #20;

        // Test load/store
        // sw $4, 4($1)
        instr = 32'hAC240004;
        wait(done); #20;

        // lw $5, 4($1)
        instr = 32'h8C250004;
        wait(done); #20;

        // Test branch
        // beq $4, $5, 8
        instr = 32'h10850008;
        wait(done); #20;

        // Test jump
        // j 256
        instr = 32'h08000100;
        wait(done); #20;

        // Test floating point
        // add.s $f0, $f1, $f2
        instr = 32'h46012000;
        wait(done); #20;

        // Test move
        // mov.s $f0, $f1
        instr = 32'h46000006;
        wait(done); #20;

        $finish;
    end

    // Monitor changes
    initial begin
        $monitor("Time=%0t rst=%b instr=%h done=%b result=%h",
                 $time, rst, instr, done, processor_out);
    end

endmodule
