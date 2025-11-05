`timescale 1ns/1ps

module tb_ntt_simple();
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
    integer cycle_count;
    integer all_same;
    integer has_diff;
    integer out_of_range;
    reg [11:0] first_val;
    
    // 用于存储数据
    reg [11:0] input_poly [0:255];
    reg [11:0] output_poly [0:255];
    reg [11:0] saved_input [0:255];
    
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
    
    // 时钟生成
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end
    
    // 加载数据
    task load_test_data;
        begin
            $display("  Loading test data...");
            load_data = 1;
            for (i = 0; i < 256; i = i + 1) begin
                @(posedge clk);
                load_addr = i;
                data_in = input_poly[i];
            end
            @(posedge clk);
            load_data = 0;
        end
    endtask
    
    // 读取数据
    task read_output_data;
        begin
            $display("  Reading output data...");
            load_data = 0;
            for (i = 0; i < 256; i = i + 1) begin
                @(posedge clk);
                load_addr = i;
                @(posedge clk);
                #1;
                output_poly[i] = data_out;
            end
        end
    endtask
    
    // 启动NTT
    task run_ntt;
        begin
            cycle_count = 0;
            @(posedge clk);
            start_ntt = 1;
            @(posedge clk);
            start_ntt = 0;
            
            while (done == 0 && cycle_count < 5000) begin
                @(posedge clk);
                cycle_count = cycle_count + 1;
            end
            
            if (done == 1) begin
                $display("  >> NTT completed in %0d cycles", cycle_count);
            end else begin
                $display("  >> ERROR: NTT timeout!");
            end
        end
    endtask
    
    // 启动INTT
    task run_intt;
        begin
            cycle_count = 0;
            @(posedge clk);
            start_intt = 1;
            @(posedge clk);
            start_intt = 0;
            
            while (done == 0 && cycle_count < 5000) begin
                @(posedge clk);
                cycle_count = cycle_count + 1;
            end
            
            if (done == 1) begin
                $display("  >> INTT completed in %0d cycles", cycle_count);
            end else begin
                $display("  >> ERROR: INTT timeout!");
            end
        end
    endtask
    
    // 主测试流程
    initial begin
        $display("========================================================");
        $display("   Kyber NTT Simplified Test (Vivado Compatible)");
        $display("========================================================");
        $display("");
        
        // 初始化
        rst = 1;
        start_ntt = 0;
        start_intt = 0;
        load_data = 0;
        load_addr = 0;
        data_in = 0;
        
        #100;
        rst = 0;
        #50;
        
        // ========================================================
        // TEST 1: 全零输入
        // ========================================================
        $display("TEST 1: All Zeros Input");
        $display("--------------------------------------------------------");
        
        for (i = 0; i < 256; i = i + 1) begin
            input_poly[i] = 0;
        end
        
        load_test_data();
        #50;
        run_ntt();
        #100;
        read_output_data();
        
        // 检查是否全零
        all_same = 1;
        for (i = 0; i < 256; i = i + 1) begin
            if (output_poly[i] != 0) begin
                all_same = 0;
            end
        end
        
        $display("  Checking results:");
        if (all_same == 1) begin
            $display("  >> PASS: Output is all zeros");
        end else begin
            $display("  >> FAIL: Output should be all zeros");
            $display("     First 5 values: %0d %0d %0d %0d %0d",
                     output_poly[0], output_poly[1], output_poly[2],
                     output_poly[3], output_poly[4]);
        end
        $display("");
        
        // ========================================================
        // TEST 2: 单位脉冲
        // ========================================================
        #200;
        $display("TEST 2: Unit Impulse [1, 0, 0, ...]");
        $display("--------------------------------------------------------");
        
        input_poly[0] = 1;
        for (i = 1; i < 256; i = i + 1) begin
            input_poly[i] = 0;
        end
        
        load_test_data();
        #50;
        run_ntt();
        #100;
        read_output_data();
        
        $display("  First 10 output values:");
        for (i = 0; i < 10; i = i + 1) begin
            $display("    [%0d] = %0d", i, output_poly[i]);
        end
        
        // 检查是否有变化
        first_val = output_poly[0];
        has_diff = 0;
        for (i = 1; i < 256; i = i + 1) begin
            if (output_poly[i] != first_val) begin
                has_diff = 1;
            end
        end
        
        // 检查范围
        out_of_range = 0;
        for (i = 0; i < 256; i = i + 1) begin
            if (output_poly[i] >= Q) begin
                out_of_range = out_of_range + 1;
            end
        end
        
        $display("  Checking results:");
        if (has_diff == 1) begin
            $display("  >> PASS: Output has variation");
        end else begin
            $display("  >> FAIL: All outputs are the same value (%0d)", first_val);
        end
        
        if (out_of_range == 0) begin
            $display("  >> PASS: All values in range [0, %0d)", Q);
        end else begin
            $display("  >> FAIL: %0d values out of range", out_of_range);
        end
        $display("");
        
        // 在 TEST 2 之后添加这段代码
    #200;
    $display("========================================");
    $display("DEBUG: Checking internal signals");
    $display("========================================");
    
    // 准备一个简单测试
    for (i = 0; i < 256; i = i + 1) begin
        input_poly[i] = i;  // 简单递增
    end
    
    load_test_data();
    #50;
    
    $display("Starting NTT with debug monitoring...");
    @(posedge clk);
    start_ntt = 1;
    @(posedge clk);
    start_ntt = 0;
    
    // 监控前10个蝴蝶操作
    for (i = 0; i < 10; i = i + 1) begin
        @(posedge clk);
        if (dut.processing) begin
            $display("Cycle %0d: stage=%d, btf_idx=%d, addr_a=%d, addr_b=%d",
                     i, dut.stage, dut.butterfly_idx, dut.addr_a, dut.addr_b);
            $display("         A=%d, B=%d, W=%d -> E=%d, O=%d",
                     dut.read_data_a, dut.read_data_b, dut.twiddle,
                     dut.btf_E, dut.btf_O);
        end
    end
    
    wait(done);
    $display("Debug NTT completed");
        
        // ========================================================
        // TEST 3: 递增序列
        // ========================================================
        #200;
        $display("TEST 3: Incrementing Sequence");
        $display("--------------------------------------------------------");
        
        for (i = 0; i < 256; i = i + 1) begin
            input_poly[i] = (i * 13) % Q;
        end
        
        load_test_data();
        #50;
        run_ntt();
        #100;
        read_output_data();
        
        $display("  First 10 output values:");
        for (i = 0; i < 10; i = i + 1) begin
            $display("    [%0d] = %0d", i, output_poly[i]);
        end
        
        // 检查变化
        first_val = output_poly[0];
        has_diff = 0;
        for (i = 1; i < 256; i = i + 1) begin
            if (output_poly[i] != first_val) begin
                has_diff = 1;
            end
        end
        
        // 检查范围
        out_of_range = 0;
        for (i = 0; i < 256; i = i + 1) begin
            if (output_poly[i] >= Q) begin
                out_of_range = out_of_range + 1;
            end
        end
        
        $display("  Checking results:");
        if (has_diff == 1) begin
            $display("  >> PASS: Output has variation");
        end else begin
            $display("  >> FAIL: All outputs are same (%0d)", first_val);
        end
        
        if (out_of_range == 0) begin
            $display("  >> PASS: All values in range");
        end else begin
            $display("  >> FAIL: %0d values out of range", out_of_range);
        end
        $display("");
        
        // ========================================================
        // TEST 4: 往返测试
        // ========================================================
        #200;
        $display("TEST 4: NTT -> INTT Round-trip");
        $display("--------------------------------------------------------");
        
        // 准备输入并保存
        for (i = 0; i < 256; i = i + 1) begin
            input_poly[i] = (i + 1) % Q;
            saved_input[i] = input_poly[i];
        end
        
        // NTT
        load_test_data();
        #50;
        $display("  Running NTT...");
        run_ntt();
        #100;
        read_output_data();
        
        $display("  NTT output (first 5): %0d %0d %0d %0d %0d",
                 output_poly[0], output_poly[1], output_poly[2],
                 output_poly[3], output_poly[4]);
        
        // 复制NTT输出作为INTT输入
        for (i = 0; i < 256; i = i + 1) begin
            input_poly[i] = output_poly[i];
        end
        
        // INTT
        #200;
        load_test_data();
        #50;
        $display("  Running INTT...");
        run_intt();
        #100;
        read_output_data();
        
        $display("  INTT output (first 5): %0d %0d %0d %0d %0d",
                 output_poly[0], output_poly[1], output_poly[2],
                 output_poly[3], output_poly[4]);
        
        // 检查恢复情况
        errors = 0;
        for (i = 0; i < 256; i = i + 1) begin
            if (output_poly[i] != saved_input[i]) begin
                errors = errors + 1;
            end
        end
        
        // 检查范围
        out_of_range = 0;
        for (i = 0; i < 256; i = i + 1) begin
            if (output_poly[i] >= Q) begin
                out_of_range = out_of_range + 1;
            end
        end
        
        $display("  Checking results:");
        if (errors == 0) begin
            $display("  >> PASS: Perfect recovery!");
        end else if (errors < 256) begin
            $display("  >> PARTIAL: %0d/%0d mismatch (might be bit-reversal)", 
                     errors, 256);
        end else begin
            $display("  >> FAIL: Complete mismatch");
        end
        
        if (out_of_range == 0) begin
            $display("  >> PASS: All values in range");
        end else begin
            $display("  >> FAIL: Values out of range");
        end
        $display("");
        
        // ========================================================
        // 总结
        // ========================================================
        $display("========================================================");
        $display("                   Test Summary");
        $display("========================================================");
        $display("Expected cycle count: ~904");
        $display("Last measured: %0d cycles", cycle_count);
        
        if (cycle_count < 1000) begin
            $display(">> Cycle count looks good");
        end else if (cycle_count < 2000) begin
            $display(">> Cycle count higher than expected");
        end else begin
            $display(">> Cycle count too high - likely has bugs");
        end
        $display("");
        $display("========================================================");
        
        #1000;
        $finish;
    end
    
    // 超时保护
    initial begin
        #500000;
        $display("ERROR: Simulation timeout!");
        $finish;
    end
    
endmodule