// 统一蝴蝶单元 - 支持NTT(CT)和INTT(GS)模式
module butterfly_unit(
    input clk,
    input rst,
    input CT_mode,            // 1: CT模式(NTT), 0: GS模式(INTT)
    input [11:0] A,           // 输入A
    input [11:0] B,           // 输入B  
    input [11:0] W,           // Twiddle factor
    output reg [11:0] E,      // 输出E（偶数索引）
    output reg [11:0] O       // 输出O（奇数索引）
);
    parameter Q = 12'd3329;
    
    // 内部寄存器（3级流水线）
    // Stage 1: 输入寄存
    reg [11:0] A_s1, B_s1, W_s1;
    reg CT_mode_s1;
    
    // Stage 2: 乘法和模约简
    reg [11:0] A_s2;
    reg [11:0] B_s2;  // ← 添加这行
    reg [11:0] BW_mod;
    reg [11:0] A_minus_B;
    reg CT_mode_s2;
    
    // 中间信号
    wire [23:0] mult_result;
    wire [11:0] mult_mod;
    
    // DIVby2函数实现
    function [11:0] DIVby2;
        input [11:0] x;
        begin
            // x/2 mod q = (x>>1) + (x[0] ? (q+1)/2 : 0)
            // (q+1)/2 = 1665
            DIVby2 = (x >> 1) + (x[0] ? 12'd1665 : 12'd0);
        end
    endfunction
    
    // 模加法
    function [11:0] mod_add;
        input [11:0] a, b;
        reg [12:0] sum;
        begin
            sum = {1'b0, a} + {1'b0, b};
            mod_add = (sum >= Q) ? sum - Q : sum[11:0];
        end
    endfunction
    
    // 模减法
    function [11:0] mod_sub;
        input [11:0] a, b;
        begin
            mod_sub = (a >= b) ? (a - b) : (a + Q - b);
        end
    endfunction
    
    // Stage 1: 寄存输入
    always @(posedge clk) begin
        if (rst) begin
            A_s1 <= 12'd0;
            B_s1 <= 12'd0;
            W_s1 <= 12'd0;
            CT_mode_s1 <= 1'b0;
        end else begin
            A_s1 <= A;
            B_s1 <= B;
            W_s1 <= W;
            CT_mode_s1 <= CT_mode;
        end
    end
    
    // 乘法器和模约简
    assign mult_result = CT_mode_s1 ? (B_s1 * W_s1) : (mod_sub(A_s1, B_s1) * W_s1);
    
    // 实例化模约简单元
    modular_reduction_3329 mod_red(
        .c(mult_result),
        .r(mult_mod)
    );
    
    // Stage 2: 计算中间结果
    always @(posedge clk) begin
        if (rst) begin
            A_s2 <= 12'd0;
            B_s2 <= 12'd0;  // ← 添加这行
            BW_mod <= 12'd0;
            A_minus_B <= 12'd0;
            CT_mode_s2 <= 1'b0;
        end else begin
            A_s2 <= A_s1;
            B_s2 <= B_s1;  // ← 添加这行
            BW_mod <= mult_mod;
            A_minus_B <= mod_sub(A_s1, B_s1);
            CT_mode_s2 <= CT_mode_s1;
        end
    end
    
    // Stage 3: 计算最终输出
    always @(posedge clk) begin
        if (rst) begin
            E <= 12'd0;
            O <= 12'd0;
        end else begin
            if (CT_mode_s2) begin
                // CT模式 (NTT): E = A + B*W, O = A - B*W
                E <= mod_add(A_s2, BW_mod);
                O <= mod_sub(A_s2, BW_mod);
            end else begin
                // GS模式 (INTT): E = (A+B)/2, O = (A-B)*W/2
                E <= DIVby2(mod_add(A_s2, B_s2));  // ← 修改这行
                O <= DIVby2(BW_mod);  // (A-B)*W/2
            end
        end
    end
endmodule