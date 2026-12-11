`timescale 1ns/1ps

module alu_tb;

    reg  [7:0] a;
    reg  [7:0] b;
    reg  [2:0] opcode;

    wire [7:0] result;
    wire       zero;
    wire       carry;
    wire       overflow;

    alu uut (
        .a(a),
        .b(b),
        .opcode(opcode),
        .result(result),
        .zero(zero),
        .carry(carry),
        .overflow(overflow)
    );

    initial begin
        $dumpfile("alu_tb.vcd");
        $dumpvars(0, alu_tb);

        // Start values
        a = 8'h00;
        b = 8'h00;
        opcode = 3'b000;
        #20;

        // ADD : 5 + 3 = 8
        a = 8'h05; b = 8'h03; opcode = 3'b000; #20;

        // ADD overflow : 127 + 1 = 128
        a = 8'h7F; b = 8'h01; opcode = 3'b000; #20;

        // ADD carry : 255 + 1 = 0, carry = 1
        a = 8'hFF; b = 8'h01; opcode = 3'b000; #20;

        // SUB : 10 - 3 = 7
        a = 8'h0A; b = 8'h03; opcode = 3'b001; #20;

        // AND : F0 & AA = A0
        a = 8'hF0; b = 8'hAA; opcode = 3'b010; #20;

        // OR : F0 | 0F = FF
        a = 8'hF0; b = 8'h0F; opcode = 3'b011; #20;

        // XOR : FF ^ 0F = F0
        a = 8'hFF; b = 8'h0F; opcode = 3'b100; #20;

        // SHL : 03 << 2 = 0C
        a = 8'h03; b = 8'h02; opcode = 3'b101; #20;

        // SHR : F0 >> 2 = 3C
        a = 8'hF0; b = 8'h02; opcode = 3'b110; #20;

        // NOT : ~3C = C3
        a = 8'h3C; b = 8'h00; opcode = 3'b111; #20;

        $finish;
    end

endmodule
