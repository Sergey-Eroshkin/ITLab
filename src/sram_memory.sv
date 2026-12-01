module sram_memory (
	input  logic       clk,
	input  logic       we,
	input  logic [7:0] addr,
	output logic [7:0] byte_out
);

	logic [7:0] mem [0:255];
	initial begin
		$readmemh("expression.hex", mem);
	end
	
	always_ff @(posedge clk) begin
		byte_out <= mem[addr];
	end

endmodule;
