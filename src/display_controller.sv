module display_contorller(
	input  logic       clk,
	input  logic [7:0] number,
	input  logic       err,
	output logic [6:0] hex0,
	output logic [6:0] hex1,
	output logic [6:0] hex2
);

logic tick;

tick_generator t(
	.clk(clk),
	.tick(tick)
);

logic [3:0] bcd1;
logic [3:0] bcd0;
logic [6:0] seg0;
logic [6:0] seg1;

bcd_converter #(.LENGTH(8))b(
	.number(number),
	.bcd0(bcd0),
	.bcd1(bcd1)
);

hex7seg_decoder h1(
	.dec(bcd1),
	.seg(seg1)
);

hex7seg_decoder h2(
	.dec(bcd0),
	.seg(seg0)
);
	
always_ff @(posedge tick) begin
	if(err) begin
		hex2 = ~7'b1001111;
		hex1 = ~7'b1010000;
		hex0 = ~7'b1010000;
	end else begin
		hex2 = ~7'b1111111;
		hex1 = seg1;
		hex0 = seg0;
	end
end

endmodule
