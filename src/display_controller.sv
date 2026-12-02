module display_controller (
    input  logic [7:0] number,
    input  logic       err,
    output logic [6:0] hex3, 
    output logic [6:0] hex2, 
    output logic [6:0] hex1, 
    output logic [6:0] hex0  
);
    logic [3:0] bcd2, bcd1, bcd0;
    logic [6:0] seg2, seg1, seg0;

    bcd_converter #(.LENGTH(8)) b (
        .number(number),
        .bcd2(bcd2),
        .bcd1(bcd1),
        .bcd0(bcd0)
    );

    hex7seg_decoder h2 ( .dec(bcd2), .seg(seg2) );
    hex7seg_decoder h1 ( .dec(bcd1), .seg(seg1) );
    hex7seg_decoder h0 ( .dec(bcd0), .seg(seg0) );
    always_comb begin
        if (err) begin
            hex3 = ~7'b1001111;
            hex2 = ~7'b1010000;
            hex1 = ~7'b1010000; 
            hex0 = ~7'b1111111; 
        end else begin
            hex3 = ~7'b1111111; 
            hex2 = seg2;        
            hex1 = seg1;        
            hex0 = seg0;       
        end
    end
endmodule