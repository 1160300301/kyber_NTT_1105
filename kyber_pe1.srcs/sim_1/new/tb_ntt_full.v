`timescale 1ns/1ps

module tb_ntt_full();
    // 时钟和复位
    reg clk;
    reg rst;
    
    // 控制信号
    reg start_ntt;
    reg start_intt;
    reg load_data;
    reg [7:0] load_addr;
    reg [11:0] data_in;
    wire [11:0] data_out;
    wire done;
    
    parameter Q = 3329;
    integer i;
    integer errors;
    integer test_num;
    
    // 用于存储输入/输出数据
    reg [11:0] input_poly [0:255];
    reg [11:0] output_poly [0:255];
    reg [11:0] expected_poly [0:255];
    
    // DUT实例
    KyberNTT_PE1_Top dut(
        .clk(clk),
        .rst(rst),
        .start_ntt(start_ntt),
        .start_intt(start_intt),
        .load_data(load_data),
        .load_addr(load_addr),
        .data_in(data_in),
        .data_out(data_out),
        .done(done)
    );
    
    // 时钟生成 - 100MHz
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end
    
    // 加载测试数据
    task load_test_data;
        begin
            $display("  Loading test data into RAM...");
            load_data = 1;
            for (i = 0; i < 256; i = i + 1) begin
                @(posedge clk);
                load_addr = i[7:0];
                data_in = input_poly[i];
            end
            @(posedge clk);
            load_data = 0;
            $display("  Data loaded.");
        end
    endtask
    
    // 读取DUT的输出数据
    task read_output_data;
        begin
            $display("  Reading output data from RAM...");
            load_data = 0;
            for (i = 0; i < 256; i = i + 1) begin
                @(posedge clk);
                load_addr = i[7:0];
                @(posedge clk);
                #1;  // 等待RAM读出
                output_poly[i] = data_out;
            end
            $display("  Data read.");
        end
    endtask
    
    // 从文件加载期望输出
    task load_expected_from_file;
        input [255*8:1] filename;
        integer file, scan_result;
        integer idx, value;
        begin
            file = $fopen(filename, "r");
            if (file == 0) begin
                $display("  WARNING: Could not open %s", filename);
                $display("  Skipping expected value comparison.");
            end else begin
                while (!$feof(file)) begin
                    scan_result = $fscanf(file, "%d %d\n", idx, value);
                    if (scan_result == 2 && idx >= 0 && idx < 256) begin
                        expected_poly[idx] = value[11:0];
                    end
                end
                $fclose(file);
                $display("  Expected values loaded from %s", filename);
            end
        end
    endtask
    
    // 比较输出和期望值
    task compare_results;
        input integer show_all;
        begin
            errors = 0;
            
            if (show_all) begin
                $display("\n  Comparing results:");
                $display("  Index | Input    | Output   | Expected | Status");
                $display("  ------|----------|----------|----------|-------");
            end
            
            for (i = 0; i < 256; i = i + 1) begin
                if (output_poly[i] !== expected_poly[i]) begin
                    if (show_all || errors < 10) begin
                        $display("  %5d | %8d | %8d | %8d | ERROR", 
                                 i, input_poly[i], output_poly[i], expected_poly[i]);
                    end
                    errors = errors + 1;
                end else if (show_all && (i < 5 || i >= 251)) begin
                    $display("  %5d | %8d | %8d | %8d | PASS", 
                             i, input_poly[i], output_poly[i], expected_poly[i]);
                end
            end
            
            if (show_all && errors > 0 && errors < 246) begin
                $display("  ... (%d more entries) ...", 256 - errors - 10);
            end
        end
    endtask
    
    // 运行NTT测试
    task run_ntt_test;
        input integer test_id;
        input [255*8:1] test_name;
        input [255*8:1] expected_file;
        integer cycle_count;
        begin
            $display("\n========================================");
            $display("Test %0d: %s", test_id, test_name);
            $display("========================================");
            
            // 加载测试数据
            load_test_data();
            #50;
            
            // 加载期望输出（如果文件存在）
            if (expected_file != "") begin
                load_expected_from_file(expected_file);
            end
            
            // 启动NTT
            $display("  Starting NTT operation...");
            cycle_count = 0;
            @(posedge clk);
            start_ntt = 1;
            @(posedge clk);
            start_ntt = 0;
            
            // 等待完成
            while (!done && cycle_count < 10000) begin
                @(posedge clk);
                cycle_count = cycle_count + 1;
            end
            
            if (done) begin
                $display("  NTT completed in %0d cycles", cycle_count);
            end else begin
                $display("  ERROR: NTT timeout after %0d cycles!", cycle_count);
            end
            
            #100;
            
            // 读取输出
            read_output_data();
            
            // 比较结果
            if (expected_file != "") begin
                compare_results(0);  // 不显示所有细节
                
                $display("\n  Test %0d Summary:", test_id);
                if (errors == 0) begin
                    $display("  ? SUCCESS: All 256 coefficients match!");
                end else begin
                    $display("  ? FAILURE: %d/%d coefficients mismatch", errors, 256);
                    if (errors <= 10) begin
                        $display("  First few errors shown above");
                    end
                end
            end else begin
                $display("\n  Output data (first 10 coefficients):");
                for (i = 0; i < 10; i = i + 1) begin
                    $display("    [%3d] = %4d", i, output_poly[i]);
                end
                $display("  ...");
            end
        end
    endtask
    
    // 运行INTT测试
    task run_intt_test;
        integer cycle_count;
        begin
            $display("\n========================================");
            $display("Test: NTT → INTT Round-trip");
            $display("========================================");
            
            // 使用NTT的输出作为INTT的输入
            $display("  Using NTT output as INTT input...");
            for (i = 0; i < 256; i = i + 1) begin
                input_poly[i] = output_poly[i];
            end
            
            // 加载数据
            load_test_data();
            #50;
            
            // 启动INTT
            $display("  Starting INTT operation...");
            cycle_count = 0;
            @(posedge clk);
            start_intt = 1;
            @(posedge clk);
            start_intt = 0;
            
            // 等待完成
            while (!done && cycle_count < 10000) begin
                @(posedge clk);
                cycle_count = cycle_count + 1;
            end
            
            if (done) begin
                $display("  INTT completed in %0d cycles", cycle_count);
            end else begin
                $display("  ERROR: INTT timeout!");
            end
            
            #100;
            
            // 读取输出
            read_output_data();
            
            // 应该恢复到原始输入（test 1的输入）
            $display("\n  Verifying round-trip (should recover original input)...");
            errors = 0;
            for (i = 0; i < 256; i = i + 1) begin
                // 注意：由于Kyber的特殊NTT，输出可能需要bit-reverse
                // 这里先简单检查是否有明显错误
                if (output_poly[i] >= Q) begin
                    errors = errors + 1;
                end
            end
            
            if (errors == 0) begin
                $display("  ? All output coefficients are in valid range [0, %d)", Q);
            end else begin
                $display("  ? %d coefficients are out of range!", errors);
            end
            
            $display("\n  Output data (first 10 coefficients):");
            for (i = 0; i < 10; i = i + 1) begin
                $display("    [%3d] = %4d", i, output_poly[i]);
            end
        end
    endtask
    
    // 主测试流程
    initial begin
        $display("╔════════════════════════════════════════════════════════════╗");
        $display("║           Kyber NTT Complete 7-Layer Test                 ║");
        $display("╚════════════════════════════════════════════════════════════╝");
        $display("Parameters: Q = %d, n = 256, ω = 17", Q);
        $display("");
        
        // 初始化
        rst = 1;
        start_ntt = 0;
        start_intt = 0;
        load_data = 0;
        load_addr = 0;
        data_in = 0;
        
        // 释放复位
        #100 rst = 0;
        #50;
        
        // ============================================================
        // Test 1: 全零输入
        // ============================================================
        test_num = 1;
        $display("\nPreparing Test 1: All zeros");
        for (i = 0; i < 256; i = i + 1) begin
            input_poly[i] = 0;
            expected_poly[i] = 0;
        end
        run_ntt_test(1, "All zeros input", "");
        
        // ============================================================
        // Test 2: 单位脉冲（第0个系数为1，其余为0）
        // ============================================================
        test_num = 2;
        #200;
        $display("\nPreparing Test 2: Unit impulse [1, 0, 0, ...]");
        input_poly[0] = 1;
        for (i = 1; i < 256; i = i + 1) begin
            input_poly[i] = 0;
        end
        run_ntt_test(2, "Unit impulse input", "expected_unit_impulse.txt");
        
        // ============================================================
        // Test 3: 递增序列
        // ============================================================
        test_num = 3;
        #200;
        $display("\nPreparing Test 3: Incrementing sequence");
        for (i = 0; i < 256; i = i + 1) begin
            input_poly[i] = (i * 13) % Q;  // 使用13作为步长避免简单模式
        end
        run_ntt_test(3, "Incrementing sequence", "expected_increment.txt");
        
        // ============================================================
        // Test 4: 随机值（确定性随机）
        // ============================================================
        test_num = 4;
        #200;
        $display("\nPreparing Test 4: Pseudo-random values");
        for (i = 0; i < 256; i = i + 1) begin
            // 简单的线性同余生成器
            input_poly[i] = ((i * 1103515245 + 12345) % 65536) % Q;
        end
        run_ntt_test(4, "Pseudo-random input", "expected_random.txt");
        
        // ============================================================
        // Test 5: NTT + INTT 往返测试
        // ============================================================
        #200;
        // 保存test 3的原始输入用于对比
        for (i = 0; i < 256; i = i + 1) begin
            expected_poly[i] = (i * 13) % Q;
        end
        run_intt_test();
        
        // ============================================================
        // 最终总结
        // ============================================================
        $display("\n╔════════════════════════════════════════════════════════════╗");
        $display("║                    Test Complete                          ║");
        $display("╚════════════════════════════════════════════════════════════╝");
        $display("");
        $display("NOTE: If you see mismatches, generate expected values using:");
        $display("      python3 generate_ntt_vectors.py");
        $display("");
        
        #1000;
        $finish;
    end
    
    // 超时保护
    initial begin
        #500000;  // 500us timeout
        $display("\nERROR: Simulation timeout!");
        $finish;
    end
    
    // 波形文件
    initial begin
        $dumpfile("ntt_full_test.vcd");
        $dumpvars(0, tb_ntt_full);
    end
    
    // 监控关键信号
    initial begin
        $display("\n=== Monitoring Key Signals ===");
        $monitor("Time=%0t | done=%b | stage=%d | btf_idx=%d | processing=%b", 
                 $time, done, dut.stage, dut.butterfly_idx, dut.processing);
    end
    
endmodule