`timescale 1ns / 1ps

module FPU(
    input [31:0] fp_in1,
    input [31:0] fp_in2,
    input [2:0] fp_control,  // Control signal for FP operations
    output reg [31:0] fp_result,
    output reg cc           // Condition code for FP comparisons
);

    // FP Control codes
    parameter FP_ADD = 3'b000;  // add.s
    parameter FP_SUB = 3'b001;  // sub.s
    parameter FP_MUL = 3'b010;  // mul.s
    parameter FP_MOV = 3'b011;  // mov.s
    parameter FP_EQ  = 3'b100;  // c.eq.s
    parameter FP_LT  = 3'b101;  // c.lt.s
    parameter FP_LE  = 3'b110;  // c.le.s

    // Internal wires for fp_adder
    wire [31:0] add_result;
    wire invalid_op;

    // Instantiate fp_adder for add/sub operations
    fp_adder fp_add_unit(
        .a(fp_in1),
        .b(fp_in2),
        .subtract(fp_control == FP_SUB),
        .result(add_result),
        .invalid_op(invalid_op)
    );

    // FP comparison function
    function automatic compare_fp;
        input [31:0] a, b;
        input [2:0] comp_type;
        begin
            case(comp_type)
                FP_EQ: compare_fp = (a == b);
                FP_LT: compare_fp = ($signed(a) < $signed(b));
                FP_LE: compare_fp = ($signed(a) <= $signed(b));
                default: compare_fp = 0;
            endcase
        end
    endfunction

    always @(*) begin
        // Result selection
        case(fp_control)
            FP_ADD, FP_SUB: fp_result = add_result;
            FP_MOV: fp_result = fp_in1;
            default: fp_result = 32'b0;
        endcase

        // Set condition code
        cc = compare_fp(fp_in1, fp_in2, fp_control);
    end

endmodule
