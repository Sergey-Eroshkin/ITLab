module bcd_converter #(parameter LENGTH = 8)(
    input  logic [LENGTH-1:0] number,
    output logic [3:0] bcd2,
    output logic [3:0] bcd1,
    output logic [3:0] bcd0
);
    logic [LENGTH + 12:0] shift;
    always_comb begin
        shift = {12'b0, number};
        for (int i = 0; i < LENGTH; i++) begin
            if (shift[LENGTH + 3 : LENGTH] >= 5) shift[LENGTH + 3 : LENGTH] += 3;
            if (shift[LENGTH + 7 : LENGTH + 4] >= 5) shift[LENGTH + 7 : LENGTH + 4] += 3;
            if (shift[LENGTH + 11 : LENGTH + 8] >= 5) shift[LENGTH + 11 : LENGTH + 8] += 3;
            shift = shift << 1;
        end
        bcd0 = shift[LENGTH + 3 : LENGTH];
        bcd1 = shift[LENGTH + 7 : LENGTH + 4];
        bcd2 = shift[LENGTH + 11 : LENGTH + 8];
    end
endmodule