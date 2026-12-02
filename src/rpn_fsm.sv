module rpn_fsm (
	input  logic clk,
	input  logic rst_n,
	input  logic start,
	input  logic tick,
	//___
	input  logic [7:0] data_out,
	input  logic [4:0] sp,
	input  logic       underflow_err,
	
	output logic [7:0] data_in,
	output logic       push,
	output logic       pop,
	//___
	input  logic [7:0] byte_out,
	
	output logic       we,
	output logic [7:0] addr,
	//___
	input  logic [7:0] alu_result,
	input  logic       zero_div_err,
	
	output logic [2:0] op_code,
	output logic [7:0] op_a,
	output logic [7:0] op_b,
	//___
	output logic [5:0] led,
	output logic [6:0] hex0,
	output logic [6:0] hex1,
	output logic [6:0] hex2
);

typedef enum logic [2:0] {
	S_IDLE,
	S_FETCH,
	S_DECODE,
	S_PUSH_OPERAND,
	S_EXEC_OP,
	S_FINISH,
	S_ERROR
} state_t;

state_t state, next_state;

logic [7:0] addr_reg;
logic [7:0] op_a_reg, op_b_reg;


rpn_stack stack(
	.clk(clk),
	.push(push),
	.pop(pop),
	.data_in(data_in),
	.data_out(data_out),
	.sp(sp),
	.underflow_err(underflow_err)
);

display_controller dis(
	.clk(clk),
	.number(tmp_reg),
	.err(err),
	.hex0(hex0),
	.hex1(hex1),
	.hex2(hex2)
);

sram_memory mem(
	.clk(clk),
	.we(we),
	.addr(addr),
	.byte_out(byte_out)
);

always_ff @(posedge clk or negedge rst_n) begin
	if(!rst_n) begin
		state <= S_IDLE;
		addr_reg <= 0;
		push <= 0;
		pop <= 0;
	end
end
 



help_fsm hfsm(
	.clk(clk),
	.rst_n(rst_n),
	.sp(sp),
	.work(work),
	.addr(addr),
	.err(err),
	.ready(ready),
	.answer(tmp_reg)
);


always_comb begin
	next_state = state;
	
	case(state)
		S_IDLE: begin
			sp = 1'd0;
			addr = 1'd0;
			if(start) next_state = S_FETCH;
		end
		S_FETCH: begin
			next_state = S_DECODE;
			led[0] = 1'b1;
		end
		S_DECODE: begin
			if(data_out == 8'b11111111) next_state = S_FINISH;
			else if(data_out[7] == 1'b0) next_state = S_PUSH_OPERAND;
			else next_state = S_EXEC_OP;
		end
		S_PUSH_OPERAND: begin
			tmp_reg_in = data_out;
			push = 1'b1;
			led[1] = 1'b1;
			addr = addr + 1'b1;
			if(err) next_state = S_ERROR;
			else next_state = S_FETCH;
		end
		S_EXEC_OP: begin
			work = 1'b1;
			led[2] = 1'b1;
			if(err) next_state = S_ERROR;
			else if(ready) next_state = S_FINISH;
		end
		S_FINISH: begin
			work = 1'b0;
			addr = addr + 1'b1;
			led[3] = 1'b1;
			if(sp != 1'd1) next_state = S_ERROR;
		end
		S_ERROR: begin
			led[4] = 1'b1;
			err = 1'b1;
		end
	endcase
end

endmodule
