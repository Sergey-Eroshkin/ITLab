module rpn_alu (
	input  logic [2:0] op_code,
	input  logic [7:0] operand_a,
	input  logic [7:0] operand_b,
	output logic [7:0] result,
	output logic       zero_div_err
);

	always_comb begin
		result = 8'b00000000;
		zero_div_err = 1'b0;
		case (op_code)
			3'd1: begin
				result = operand_a + operand_b;
			end
			3'd2: begin
				result = operand_a - operand_b;
			end
			3'd3: begin
				result = operand_a * operand_b;
			end
			3'd1: begin
				if(operand_b == 1'b0) begin
					zero_div_err = 1'b1;
					result = 8'b00000000;
				end else result = operand_a / operand_b;
			end
			default: begin
				result = 8'b00000000;
			end
		endcase
	end

endmodule;
