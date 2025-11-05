// dual_port_ram.v - 改进版，确保初始化
module dual_port_ram #(
    parameter ADDR_WIDTH = 8,
    parameter DATA_WIDTH = 12
)(
    input clk,
    // 端口A
    input [ADDR_WIDTH-1:0] addr_a,
    input [DATA_WIDTH-1:0] din_a,
    input we_a,
    output reg [DATA_WIDTH-1:0] dout_a,
    // 端口B
    input [ADDR_WIDTH-1:0] addr_b,
    input [DATA_WIDTH-1:0] din_b,
    input we_b,
    output reg [DATA_WIDTH-1:0] dout_b
);
    // RAM存储
    reg [DATA_WIDTH-1:0] ram [0:(1<<ADDR_WIDTH)-1];
    
    // 初始化RAM为0（重要！避免x态）
    integer i;
    initial begin
        for (i = 0; i < (1<<ADDR_WIDTH); i = i + 1) begin
            ram[i] = 0;
        end
    end
    
    // 端口A操作
    always @(posedge clk) begin
        if (we_a)
            ram[addr_a] <= din_a;
        dout_a <= ram[addr_a];
    end
    
    // 端口B操作
    always @(posedge clk) begin
        if (we_b)
            ram[addr_b] <= din_b;
        dout_b <= ram[addr_b];
    end
endmodule