// address_generator.v
module address_generator(
    input [2:0] stage,
    input [6:0] butterfly_idx,
    input is_ntt,
    output reg [7:0] addr_a,
    output reg [7:0] addr_b
);
    wire [7:0] m = 1 << (7 - stage);  // 2^(l-i)
    wire [7:0] k = butterfly_idx;
    
    always @(*) begin
        if (is_ntt) begin
            // NTT地址模式
            addr_a = (k / m) * 2 * m + (k % m);
            addr_b = addr_a + m;
        end else begin
            // INTT地址模式（相同但stage反向）
            addr_a = (k / m) * 2 * m + (k % m);
            addr_b = addr_a + m;
        end
    end
endmodule