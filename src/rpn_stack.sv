module rpn_stack #(
	parameter int DEPTH = 16 
) (
	input  logic 		 clk,
	input  logic 		 rst_n,
	input  logic 		 push,
	input  logic 	    pop,
	input  logic [7:0] data_in,
	output logic [7:0] data_out,
	output logic [4:0] sp,
	output logic 		 underflow_err
);

	logic [7:0] mem [0:DEPTH - 1];
	logic [4:0] sp_reg = 5'b00000;
	assign sp = sp_reg;
	assign underflow_err = underflow_err & (sp_reg == 5'b00000);

	assign data_out = (sp_reg > 5'b00000) ? mem[sp_reg - 1'b1] : 8'b00000000;  // ???
	
	always_ff @(posedge clk or negedge rst_n) begin
		if(!rst_n) sp_reg <= 5'b00000;
		else begin
			if(push) begin
				if(sp_reg < DEPTH) begin
					mem[sp_reg] <= data_in;
					sp_reg <= sp_reg + 1'b1;
				end
			end
			else if(pop) begin
				if(sp_reg > 0) begin
					sp_reg <= sp_reg - 1'b1;
					//data_out <= mem[sp_reg];   <-------- ???
				end
			end
		end
	end

endmodule;
