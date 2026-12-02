module rpn_fsm (
    input  logic       clk,
    input  logic       rst_n,
    input  logic       start,        
    input  logic       tick,         
    
    output logic [4:0] led,
    output logic [7:0] hex_number,   
    output logic       err_out       
);

    logic       push, pop;
    logic [7:0] data_in, data_out;
    logic [4:0] sp;
    logic       underflow_err;
    
    logic [2:0] op_code;
    logic [7:0] op_a, op_b;
    logic [7:0] alu_result;
    logic       zero_div_err;
    
    logic [7:0] addr;
	 logic [7:0] byte_out;

    assign err_out = underflow_err | zero_div_err;

    rpn_stack stack (
        .clk(clk),
        .rst_n(rst_n),
        .push(push),
        .pop(pop),
        .data_in(data_in),
        .data_out(data_out),
        .sp(sp),
        .underflow_err(underflow_err)
    );

    rpn_alu alu (
        .op_code(op_code),
        .operand_a(op_a),
        .operand_b(op_b),
        .result(alu_result),
        .zero_div_err(zero_div_err)
    );

    sram_memory mem (
        .clk(clk),
        .we(1'b0),
        .addr(addr),
        .byte_out(byte_out)
    );

    typedef enum logic [3:0] {
        S_IDLE,
        S_FETCH,
        S_DECODE,
        S_PUSH_OPERAND,
        S_POP_B,
        S_POP_A,
        S_EXEC,
        S_PUSH_RES,
        S_WAIT,
        S_FINISH,
        S_ERROR
    } state_t;

    state_t state, next_state;

    logic [7:0] addr_reg;
    logic [7:0] op_a_reg, op_b_reg;
    logic [2:0] op_code_reg;

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state <= S_IDLE;
            addr_reg <= 8'd0;
            push <= 1'b0;
            pop <= 1'b0;
            data_in <= 8'd0;
            op_a_reg <= 8'd0;
            op_b_reg <= 8'd0;
            op_code_reg <= 3'd0;
            led <= 5'b000000;
            hex_number <= 8'd0;
        end else begin
            push <= 1'b0;
            pop  <= 1'b0;
            case (state)
                S_IDLE: begin
                    addr_reg <= 8'd0;
                    led <= 5'b000000;
                    hex_number <= 8'd0;
                end
                S_FETCH: begin
                    led[0] <= 1'b1;
                end
					 S_DECODE: begin
                    if (byte_out[7] == 1'b1 && byte_out != 8'hFF) begin
                        op_code_reg <= byte_out[2:0];
                    end
                end
                S_PUSH_OPERAND: begin
                    data_in <= {1'b0, byte_out[6:0]}; 
                    push    <= 1'b1;
                    led[1]  <= 1'b1;
                    hex_number <= {1'b0, byte_out[6:0]};
                end
                S_POP_B: begin
                    op_b_reg <= data_out;
                    pop      <= 1'b1;
                    led[2]   <= 1'b1;
                end
                S_POP_A: begin
                    op_a_reg <= data_out;
                    pop      <= 1'b1;
                end
                S_EXEC: begin
                    data_in <= alu_result;
                    push    <= 1'b1;
                    hex_number <= alu_result;
                end
                S_WAIT: begin
                    if (tick) begin
                        addr_reg <= addr_reg + 1'b1;
                    end
                end
                S_FINISH: begin
                    led[3] <= 1'b1;
                    hex_number <= data_out; 
                end
                S_ERROR: begin
                    led[4] <= 1'b1;
                    hex_number <= 8'hEE; // <---- код для отображения Err
                end
            endcase
        end
    end

    always_comb begin
        next_state = state;

        case (state)
            S_IDLE:
                if (start) next_state = S_FETCH;
            S_FETCH:
                next_state = S_DECODE;
            S_DECODE: begin
                if (byte_out == 8'hFF) begin
                    next_state = S_FINISH;
                end else if (byte_out[7] == 1'b0) begin
                    next_state = S_PUSH_OPERAND;
                end else begin
                    if (sp < 5'd2) next_state = S_ERROR;
                    else next_state = S_POP_B;
                end
            end
            S_PUSH_OPERAND:
                next_state = S_WAIT;
            S_POP_B:
                next_state = S_POP_A;
            S_POP_A:
                next_state = S_EXEC;
            S_EXEC: begin
                if (err_out) next_state = S_ERROR;
                else         next_state = S_WAIT;
            end
            S_WAIT:
                if (tick) next_state = S_FETCH;
            S_FINISH: begin
                if (sp != 5'd1) next_state = S_ERROR;
            end
            S_ERROR:
                next_state = S_ERROR; 
            default:
                next_state = S_IDLE;
        endcase
    end
    assign addr = addr_reg;
    
    assign op_a = op_a_reg;
    assign op_b = op_b_reg;
    assign op_code = op_code_reg;

endmodule