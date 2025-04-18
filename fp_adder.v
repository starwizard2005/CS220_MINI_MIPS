`timescale 1ns / 1ps

module fp_adder(
    input [31:0] a,
    input [31:0] b,
    input subtract,         // 0 for add, 1 for subtract
    output reg [31:0] result,
    output reg invalid_op  // For NaN and invalid operations
);

    reg sign_a, sign_b, final_sign;
    reg [7:0] exp_a, exp_b, final_exp;
    reg [23:0] frac_a, frac_b;  // 24 bits including hidden 1
    reg [24:0] aligned_a, aligned_b; // 25 bits for addition overflow
    reg [24:0] sum;
    reg [7:0] exp_diff;
    integer shift_amount;

    always @(*) begin
        // Extract components
        sign_a = a[31];
        sign_b = subtract ? ~b[31] : b[31];  // Flip sign for subtraction
        exp_a = a[30:23];
        exp_b = b[30:23];
        frac_a = {1'b1, a[22:0]};  // Add hidden 1
        frac_b = {1'b1, b[22:0]};  // Add hidden 1
        
        // Check for special cases (NaN, infinity, zero)
        if ((exp_a == 8'hFF && |a[22:0]) || (exp_b == 8'hFF && |b[22:0])) begin
            // NaN input
            result = 32'h7FFFFFFF;  // NaN output
            invalid_op = 1;
            
        end else if (exp_a == 8'h00) begin
            // A is zero or denormal, return B
            result = subtract ? {~b[31], b[30:0]} : b;
            invalid_op = 0;
            
        end else if (exp_b == 8'h00) begin
            // B is zero or denormal, return A
            result = a;
            invalid_op = 0;
            
        end else begin
            invalid_op = 0;
            
            // Align fractions
            if (exp_a >= exp_b) begin
                exp_diff = exp_a - exp_b;
                aligned_a = {frac_a, 1'b0};
                aligned_b = {frac_b, 1'b0} >> exp_diff;
                final_exp = exp_a;
            end else begin
                exp_diff = exp_b - exp_a;
                aligned_b = {frac_b, 1'b0};
                aligned_a = {frac_a, 1'b0} >> exp_diff;
                final_exp = exp_b;
            end

            // Add/subtract aligned fractions
            if (sign_a == sign_b)
                sum = aligned_a + aligned_b;
            else if (aligned_a >= aligned_b)
                sum = aligned_a - aligned_b;
            else
                sum = aligned_b - aligned_a;

            // Determine final sign
            if (aligned_a >= aligned_b)
                final_sign = sign_a;
            else
                final_sign = sign_b;

            // Normalize result
            if (sum[24]) begin  // Overflow, shift right
                sum = sum >> 1;
                final_exp = final_exp + 1;
            end else begin
                // Find leading 1
                shift_amount = 0;
                while (sum[23] == 0 && shift_amount < 24 && sum != 0) begin
                    sum = sum << 1;
                    shift_amount = shift_amount + 1;
                    final_exp = final_exp - 1;
                end
            end

            // Check for overflow/underflow
            if (final_exp >= 255)
                result = {final_sign, 8'hFF, 23'h0};  // Infinity
            else if (final_exp <= 0 || sum == 0)
                result = {final_sign, 31'h0};  // Zero
            else
                result = {final_sign, final_exp[7:0], sum[22:0]};
        end
    end

endmodule
