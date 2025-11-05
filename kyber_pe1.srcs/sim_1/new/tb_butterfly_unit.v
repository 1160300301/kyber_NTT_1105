`timescale 1ns/1ps

module tb_butterfly_unit();
    // 时钟和复位
    reg clk;
    reg rst;
    
    // 输入信号
    reg CT_mode;
    reg [11:0] A, B, W;
    
    // 输出信号
    wire [11:0] E, O;
    
    // 参数
    parameter Q = 12'd3329;
    
    // DUT实例
    butterfly_unit dut(
        .clk(clk),
        .rst(rst),
        .CT_mode(CT_mode),
        .A(A),
        .B(B),
        .W(W),
        .E(E),
        .O(O)
    );
    
    // 时钟生成
    initial begin
        clk = 0;
        forever #5 clk = ~clk;  // 100MHz
    end
    
    // 测试任务 - CT模式（NTT）
    task test_ct_mode;
        input [11:0] a_in, b_in, w_in;
        reg [11:0] expected_e, expected_o;
        reg [23:0] bw_temp;
        reg [11:0] bw_mod;
        begin
            // 设置输入
            CT_mode = 1;
            A = a_in;
            B = b_in;
            W = w_in;
            
            // 计算期望值
            // E = (A + B*W) mod q
            // O = (A - B*W) mod q
            bw_temp = b_in * w_in;
            bw_mod = bw_temp % Q;
            
            if ((a_in + bw_mod) >= Q)
                expected_e = a_in + bw_mod - Q;
            else
                expected_e = a_in + bw_mod;
            
            if (a_in >= bw_mod)
                expected_o = a_in - bw_mod;
            else
                expected_o = a_in + Q - bw_mod;
            
            // 等待流水线延迟（3个周期）
            repeat(4) @(posedge clk);
            
            // 检查结果
            $display("CT Mode Test:");
            $display("  Input: A=%d, B=%d, W=%d", a_in, b_in, w_in);
            $display("  Expected: E=%d, O=%d", expected_e, expected_o);
            $display("  Got:      E=%d, O=%d", E, O);
            
            if (E !== expected_e || O !== expected_o) begin
                $display("  ERROR: Mismatch!");
            end else begin
                $display("  PASS!");
            end
            $display("");
        end
    endtask
    
    // 测试任务 - GS模式（INTT）
    task test_gs_mode;
        input [11:0] a_in, b_in, w_in;
        reg [11:0] expected_e, expected_o;
        reg [12:0] sum;
        reg [11:0] diff;
        reg [23:0] diff_w;
        reg [11:0] diff_w_mod;
        begin
            // 设置输入
            CT_mode = 0;
            A = a_in;
            B = b_in;
            W = w_in;
            
            // 计算期望值
            // E = (A + B) / 2 mod q
            // O = (A - B) * W / 2 mod q
            
            // 计算 (A + B) / 2
            sum = a_in + b_in;
            if (sum >= Q) 
                sum = sum - Q;
            expected_e = (sum >> 1) + (sum[0] ? 12'd1665 : 12'd0);  // DIVby2
            
            // 计算 (A - B) * W / 2
            if (a_in >= b_in)
                diff = a_in - b_in;
            else
                diff = a_in + Q - b_in;
                
            diff_w = diff * w_in;
            diff_w_mod = diff_w % Q;
            expected_o = (diff_w_mod >> 1) + (diff_w_mod[0] ? 12'd1665 : 12'd0);  // DIVby2
            
            // 等待流水线延迟
            repeat(4) @(posedge clk);
            
            // 检查结果
            $display("GS Mode Test:");
            $display("  Input: A=%d, B=%d, W=%d", a_in, b_in, w_in);
            $display("  Expected: E=%d, O=%d", expected_e, expected_o);
            $display("  Got:      E=%d, O=%d", E, O);
            
            if (E !== expected_e || O !== expected_o) begin
                $display("  ERROR: Mismatch!");
            end else begin
                $display("  PASS!");
            end
            $display("");
        end
    endtask
    
    // 主测试流程
    initial begin
        $display("=== Testing Butterfly Unit ===");
        $display("Q = %d", Q);
        $display("");
        
        // 初始化
        rst = 1;
        CT_mode = 0;
        A = 0;
        B = 0;
        W = 0;
        
        // 释放复位
        #20 rst = 0;
        #10;
        
        // 测试CT模式（NTT）
        $display("--- CT Mode (NTT) Tests ---");
        test_ct_mode(12'd100, 12'd200, 12'd17);    // ω = 17
        test_ct_mode(12'd1000, 12'd500, 12'd289);  // ω^2 = 289
        test_ct_mode(12'd3328, 12'd1, 12'd3328);    // 边界情况
        test_ct_mode(12'd0, 12'd0, 12'd1);          // 零输入
        
        // 测试GS模式（INTT）  
        $display("--- GS Mode (INTT) Tests ---");
        test_gs_mode(12'd100, 12'd200, 12'd17);
        test_gs_mode(12'd1000, 12'd500, 12'd289);
        test_gs_mode(12'd3328, 12'd1, 12'd3328);
        test_gs_mode(12'd150, 12'd150, 12'd1);     // A = B的情况
        
        #50;
        $display("=== Test Completed ===");
        $finish;
    end
    
    // 波形文件
    initial begin
        $dumpfile("butterfly_test.vcd");
        $dumpvars(0, tb_butterfly_unit);
    end
endmodule