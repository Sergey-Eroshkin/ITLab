module rpn_fsm (
    input  logic       clk,
    input  logic       rst_n,
    input  logic       start,        
    input  logic       tick,         
   
    output logic       stack_push,
    output logic       stack_pop,
    output logic [7:0] stack_data_in,
    input  logic [7:0] stack_data_out,
    input  logic [4:0] stack_sp,
    
    output logic [7:0] sram_addr,
    input  logic [7:0] sram_data_out,
    
    output logic [2:0] alu_op_code,
    output logic [7:0] alu_op_a,
    output logic [7:0] alu_op_b,
    input  logic [7:0] alu_result,
    input  logic       alu_zero_div,
    
    output logic [3:0] hex_data,     
    output logic [4:0] leds,         
    output logic [1:0] fsm_state_out 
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

always_ff @(posedge clk or negedge rst_n) begin
	if(!rst_n) state <= S_IDLE;
	else state <= next_state;	
end

logic [4:0] sp = 5'b00000;
logic [7:0] addr = 8'b00000000;
logic push = 1'b0, pop = 1'b0, err = 1'b0;
logic [7:0] tmp_reg_in = 8'b00000000;
logic [7:0] tmp_reg_out = 8'b00000000;

rpn_stack stack(
	.clk(clk),
	.rst_n(rst_n),
	.push(push),
	.pop(pop),
	.data_in(tmp_reg_in),
	.data_out(tmp_reg_out),
	.sp(sp),
	.underflow_err(err)
);

always_comb begin
	next_state = state;
	
	case(state) begin
		S_IDLE: begin
			sp = 1'd0;
			addr = 1'd0;
			if(start) next_state = S_FETCH;
		end
		S_FETCH: begin
			next_state = S_DECODE;
			leds[0] = 1'b1;
		end
		S_DECODE: begin
			if(sram_data_out == 8'b11111111) next_state = S_FINISH;
			else if(sram_data_out[7] = 1'b0) next_state = S_PUSH_OPERAND;
			else next_state = S_EXEC_OP;
		end
		S_PUSH_OPERAND: begin
			tmp_reg_in = sram_data_out;
			push = 1'b1;
			leds[1] = 1'b1;
			addr = addr + 1'b1;
			if(err) next_state = S_ERROR;
			else next_state = S_FETCH;
		end
		S_EXEC_OP: begin
			work = 1'b1;
			leds[2] = 1'b1;
			if(ready) next_state = S_FINISH;
		end
		S_FINISH: begin
			work = 1'b0;
			addr = addr + 1'b1;
			leds[3] = 1'b1;
			if(sp != 1'd1) next_state = S_ERROR;
		end
		S_ERROR: begin
			leds[4] = 1'b1;
			
		end
	endcase
end

endmodule
