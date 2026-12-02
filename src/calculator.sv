module top_calculator (
    input  logic        clk, 
	 input  logic        rst_n,
	 input  logic        start,    
    output logic [4:0]  led,
    output logic [6:0]  hex3,
    output logic [6:0]  hex2,
    output logic [6:0]  hex1,
    output logic [6:0]  hex0
);
    logic tick;
    logic [7:0] hex_number;
    logic err_out;

    tick_generator #(
        .DIV_LIMIT(50_000_000) 
    ) tick_gen (
        .clk(clk),
        .rst_n(rst_n),
        .tick(tick)
    );
    logic [6:0] hex0_int, hex1_int, hex2_int, hex3_int;

    rpn_fsm main (
        .clk(clk),
        .rst_n(rst_n),
        .start(start),
        .tick(tick),
        .led(led),             
        .hex_number(hex_number),
        .err_out(err_out)
    );

    display_controller display (
        .number(hex_number),
        .err(err_out),
        .hex3(hex3),
        .hex2(hex2),
        .hex1(hex1),
        .hex0(hex0)
    );

endmodule