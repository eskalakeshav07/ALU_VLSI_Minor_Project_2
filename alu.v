module alu (
    input  wire [7:0] a,
    input  wire [7:0] b,
    input  wire [2:0] opcode,
    output reg  [7:0] result,
    output reg        zero,
    output reg        carry,
    output reg        overflow
);

    reg [8:0] temp;

    always @(*) begin
        result   = 8'b0;
        carry    = 1'b0;
        overflow = 1'b0;
        temp     = 9'b0;

        case (opcode)
            3'b000: begin              // ADD
                temp     = a + b;
                result   = temp[7:0];
                carry    = temp[8];
                overflow = (a[7] == b[7]) && (result[7] != a[7]);
            end

            3'b001: begin              // SUB
                temp     = a - b;
                result   = temp[7:0];
                carry    = temp[8];
                overflow = (a[7] != b[7]) && (result[7] != a[7]);
            end

            3'b010: result = a & b;    // AND

            3'b011: result = a | b;    // OR

            3'b100: result = a ^ b;    // XOR

            3'b101: result = a << b[2:0];  // SHL

            3'b110: result = a >> b[2:0];  // SHR

            3'b111: result = ~a;           // NOT

            default: result = 8'b0;
        endcase

        zero = (result == 8'b0);
    end

endmodule
