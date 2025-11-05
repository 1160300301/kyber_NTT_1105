`timescale 1ns/1ps

module tb_twiddle_rom();
    reg [6:0] addr;
    wire [11:0] twiddle;
    
    parameter Q = 3329;
    parameter OMEGA = 17;  // 256-th primitive root of unity
    
    integer errors;
    integer i;
    
    // DUT实例
    twiddle_rom dut(
        .addr(addr),
        .twiddle(twiddle)
    );
    
    // 模幂运算函数：计算 (base^exp) mod q
    function [11:0] mod_exp;
        input [11:0] base;
        input [8:0] exp;
        reg [23:0] result;
        reg [23:0] b;
        reg [8:0] e;
        begin
            result = 1;
            b = base;
            e = exp;
            
            while (e > 0) begin
                if (e[0]) begin  // 如果e是奇数
                    result = (result * b) % Q;
                end
                b = (b * b) % Q;
                e = e >> 1;
            end
            mod_exp = result[11:0];
        end
    endfunction
    
    // Bit-reversal函数（6位）
    function [6:0] bit_reverse;
        input [6:0] val;
        integer j;
        begin
            bit_reverse = 0;
            for (j = 0; j < 7; j = j + 1) begin
                bit_reverse[j] = val[6-j];
            end
        end
    endfunction
    
    // 测试任务
    task check_twiddle;
        input [6:0] address;
        reg [6:0] br_k;
        reg [8:0] exponent;
        reg [11:0] expected;
        begin
            addr = address;
            #10;  // 等待组合逻辑稳定
            
            // 计算期望值：ω^(br(k)+1) mod q
            br_k = bit_reverse(address);
            exponent = br_k + 1;
            expected = mod_exp(OMEGA, exponent);
            
            if (twiddle !== expected) begin
                $display("ERROR: addr=%3d, br=%3d, exp=%3d, got=%4d, expected=%4d", 
                         address, br_k, exponent, twiddle, expected);
                errors = errors + 1;
            end else begin
                $display("PASS:  addr=%3d, br=%3d, exp=%3d, twiddle=%4d", 
                         address, br_k, exponent, twiddle);
            end
        end
    endtask
    
    // 主测试流程
    initial begin
        $display("=== Testing Twiddle ROM ===");
        $display("Q = %d, ω = %d", Q, OMEGA);
        $display("Testing all 128 entries...");
        $display("");
        
        errors = 0;
        
        // 测试所有128个地址
        for (i = 0; i < 128; i = i + 1) begin
            check_twiddle(i[6:0]);
        end
        
        $display("");
        $display("=== Test Summary ===");
        if (errors == 0) begin
            $display("SUCCESS: All 128 twiddle factors are correct!");
        end else begin
            $display("FAILURE: %d errors found out of 128 tests", errors);
        end
        $display("");
        
        // 额外验证：检查 ω^256 ≡ 1 (mod q)
        $display("=== Additional Verification ===");
        $display("Checking ω^256 mod q = 1...");
        if (mod_exp(OMEGA, 256) == 1) begin
            $display("PASS: ω^256 ≡ 1 (mod %d) ?", Q);
        end else begin
            $display("ERROR: ω^256 ≡ %d (mod %d), expected 1", 
                     mod_exp(OMEGA, 256), Q);
        end
        
        // 验证 ω^128 ≡ -1 (mod q)
        $display("Checking ω^128 mod q = -1 (or %d)...", Q-1);
        if (mod_exp(OMEGA, 128) == Q-1) begin
            $display("PASS: ω^128 ≡ -1 (mod %d) ?", Q);
        end else begin
            $display("ERROR: ω^128 ≡ %d (mod %d), expected %d", 
                     mod_exp(OMEGA, 128), Q, Q-1);
        end
        
        $display("");
        $display("=== Test Completed ===");
        $finish;
    end
    
    // 波形文件
    initial begin
        $dumpfile("twiddle_rom_test.vcd");
        $dumpvars(0, tb_twiddle_rom);
    end
endmodule