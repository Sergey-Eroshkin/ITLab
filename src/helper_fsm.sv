module help_fsm(
	input  logic       clk,
	input  logic       rst_n,
	input  logic       we,
	input  logic       work,
	input  logic [7:0] addr,
	
	output logic       ready,
	output logic [7:0] answer
);

typedef enum logic [2:0] {
	S_ERROR,
	S_IDLE,
	S_READ_A,
	S_READ_B,
	S_READ_OP;
	S_EXEC,
	S_WRITE,
	S_FINISH
} state_t;

rpn_stack stack(
);

logic [7:0] op_a,
		[7:0] op_b,
		[7:0] res,
		[2:0] op_code,
		[7:0] data_in,
		[7:0] data_out;
logic err = 1'b0;

rpn_alu alu(
	.op_code(op_code),
	.operand_a(op_a),
	.operand_b(op_b),
	.result(res),
	.zero_div_err(err)
);

sram_memory mem(
	.clk(clk),
	.we(we),
	.addr(addr),
	.byte_out(data_out)
);

state_t state, next_state;

always_ff @(posedge clk or negedge rst_n) begin
	if(!rst_n) state <= S_IDLE;
	state <= next_state;
end

always_comb begin
	next_state = state;
	
	case(state) begin
		S_IDLE: begin
			//...
			ready = 1'b0;
			if(work) next_state = S_READ_A;
		end
		S_READ_A: begin
			if(sp < 1'd2) next_state = S_ERROR;
			else begin
				op_a = data_out;
				pop = 1'b1;
				next_state = S_READ_B;
			end
		end
		S_READ_B: begin
			op_b = data_out;
			pop = 1'b1;
			next_state = S_READ_OP;
		end
		S_READ_OP: begin
			op_code = data_out;
			pop = 1'b1;
			next_state = S_EXEC;
		end
		S_EXEC: begin
			if(err) next_state = S_ERROR;
			else begin
				answer = res;
				next_state = S_WRITE;
			end
		end
		S_WRITE: begin
			push = 1'b1;
			data_in = answer;
			next_state = S_FINISH;
		end
		S_FINISH: begin
			ready = 1'b1;
			if(!work) next_state = S_IDLE;
		end
end

endmodule;
