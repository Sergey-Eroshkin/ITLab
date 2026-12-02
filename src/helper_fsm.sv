module help_fsm(
	input  logic       clk,
	input  logic       rst_n,
	input  logic [4:0] sp,
	input  logic       work,
	input  logic [7:0] addr,
	
	output logic       err,
	output logic       ready,
	output logic [7:0] answer
);

typedef enum logic [2:0] {
	S_ERROR,
	S_IDLE,
	S_READ_A,
	S_READ_B,
	S_READ_OP,
	S_EXEC,
	S_WRITE,
	S_FINISH
} state_t;

logic [7:0] op_a;
logic [7:0] op_b;
logic [7:0] res;
logic [2:0] op_code;
logic [7:0] data_in;
logic [7:0] data_out;
logic push = 0, pop = 0;
		
rpn_stack stack(
	.clk(clk),
	.push(push),
	.pop(pop),
	.data_in(data_in),
	.data_out(data_out),
	.sp(sp),
	.underflow_err(err)
);

rpn_alu alu(
	.op_code(op_code),
	.operand_a(op_a),
	.operand_b(op_b),
	.result(res),
	.zero_div_err(err)
);



state_t state, next_state;

always_ff @(posedge clk or negedge rst_n) begin
	if(!rst_n) state <= S_IDLE;
	else state <= next_state;
end

always_comb begin
	next_state = state;
	
	case(state)
		S_IDLE: begin
			//...
			ready = 1'b0;
			if(work) next_state = S_READ_A;
		end
		S_READ_A: begin
			if(sp < 1'd2) next_state = S_ERROR;
			else begin
				pop = 1'b1;
				op_a = data_out;
				next_state = S_READ_B;
			end
		end
		S_READ_B: begin
			pop = 1'b1;
			op_b = data_out;
			next_state = S_READ_OP;
		end
		S_READ_OP: begin
			pop = 1'b1;
			op_code = data_out;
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
		S_ERROR: begin
			err = 1'b1;
		end
	endcase
end

endmodule
