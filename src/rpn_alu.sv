module rpn_alu (
	input  logic [2:0] op_code,
	input  logic [7:0] operand_a,
	input  logic [7:0] operand_b,
	output logic [7:0] result,
	output logic       zero_div_err
);

	logic signed [7:0] s_a;
	logic signed [7:0] s_b;
	
	assign s_a = operand_a;
	assign s_b = operand_b;

	always_comb begin
		result = 8'b00000000;
		zero_div_err = 1'b0;
		
		case (op_code)
			3'd1: begin
				result = s_a + s_b;
			end
			3'd2: begin
				result = s_a - s_b;
			end
			3'd3: begin
				result = s_a * s_b;
			end
			3'd4: begin
				if (operand_b == 8'd0) begin
					zero_div_err = 1'b1;
					result = 8'b00000000;
				end else begin
					result = s_a / s_b;
				end
			end
			default: begin
				result = 8'b00000000;
			end
		endcase
	end

endmodule