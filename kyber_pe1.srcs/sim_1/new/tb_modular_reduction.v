`timescale 1ns/1ps

module tb_modular_reduction();
    reg [23:0] c;
    wire [11:0] r;
    
    // 测试参数
    parameter Q = 3329;
    
    // DUT实例
    modular_reduction_3329 dut(
        .c(c),
        .r(r)
    );
    
    // 测试任务
    task check_reduction;
        input [23:0] test_input;
        input [11:0] expected;
        begin
            c = test_input;
            #10;  // 等待组合逻辑稳定
            
            if (r !== expected) begin
                $display("ERROR: c=%d, got r=%d, expected=%d", 
                         test_input, r, expected);
            end else begin
                $display("PASS: c=%d -> r=%d", test_input, r);
            end
        end
    endtask
    
    initial begin
        $display("=== Testing Modular Reduction Unit ===");
        $display("q = %d", Q);
        
        // 测试用例1：小数值
        check_reduction(24'd100, 12'd100);
        
        // 测试用例2：恰好是q
        check_reduction(24'd3329, 12'd0);
        
        // 测试用例3：2*q
        check_reduction(24'd6658, 12'd0);
        
        // 测试用例4：最大的12x12乘法结果
        check_reduction(24'd16769025, 12'd852);  // (4095*4095) mod 3329
        
        // 测试用例5：一些随机值
        check_reduction(24'd10000, 12'd13);       // 10000 mod 3329
        check_reduction(24'd50000, 12'd65);      // 50000 mod 3329
        check_reduction(24'd123456, 12'd283);    // 123456 mod 3329
        
        // 测试边界情况
        check_reduction(24'd3328, 12'd3328);      // q-1
        check_reduction(24'd3330, 12'd1);         // q+1
        
        $display("\n=== Test Completed ===");
        $finish;
    end
endmodule