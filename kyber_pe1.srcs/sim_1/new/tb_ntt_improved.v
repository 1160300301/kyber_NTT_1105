`timescale 1ns/1ps

module tb_ntt_improved();
    reg clk, rst;
    reg start_ntt;
    reg load_data;
    reg [7:0] load_addr;
    reg [11:0] data_in;
    wire [11:0] data_out;
    wire done;
    
    integer i, j;
    reg [11:0] actual_output [0:255];
    reg [11:0] min_val, max_val;
    reg all_zero;
    
    KyberNTT_PE1_Top dut(
        .clk(clk),
        .rst(rst),
        .start_ntt(start_ntt),
        .start_intt(1'b0),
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
    
    // 主测试流程
    initial begin
        $display("========================================");
        $display("  Kyber NTT Enhanced Debug Test");
        $display("========================================\n");
        
        // 初始化
        rst = 1;
        start_ntt = 0;
        load_data = 0;
        load_addr = 0;
        data_in = 0;
        
        repeat(10) @(posedge clk);
        rst = 0;
        repeat(5) @(posedge clk);
        
        // ========== 阶段1：加载数据 ==========
        $display("[Phase 1] Loading test data...");
        load_data = 1;
        for (i = 0; i < 256; i = i + 1) begin
            @(posedge clk);
            load_addr = i[7:0];
            data_in = i[11:0];
        end
        @(posedge clk);
        load_data = 0;
        $display("  ? Data loaded (0, 1, 2, ..., 255)\n");
        
        repeat(10) @(posedge clk);
        
        // ========== 阶段2：启动NTT ==========
        $display("[Phase 2] Starting NTT computation...");
        @(posedge clk);
        start_ntt = 1;
        @(posedge clk);
        start_ntt = 0;
        
        wait(done);
        $display("  ? NTT computation completed\n");
        
        repeat(10) @(posedge clk);
        
        // ========== 阶段3：调试信息 ==========
        $display("[Phase 3] Debug Information:");
        $display("  final_stage      = %d", dut.final_stage);
        $display("  operation_done   = %b", dut.operation_done);
        $display("  output_from_bank1= %b", dut.output_from_bank1);
        $display("  Expected: output from Bank%d\n", dut.output_from_bank1);
        
        // ========== 阶段4：直接检查RAM内容 ==========
        $display("[Phase 4] Direct RAM Content Check (first 16):");
        $display("  Addr | Bank0 | Bank1");
        $display("  -----|-------|-------");
        for (i = 0; i < 16; i = i + 1) begin
            $display("  %4d | %5d | %5d", 
                     i, 
                     dut.ram_bank0.ram[i],
                     dut.ram_bank1.ram[i]);
        end
        $display("");
        
                // ========== 阶段5：通过端口读取输出（最终版）==========
        $display("[Phase 5] Reading outputs through data_out port...");
        $display("  First 16 outputs:");
        
        // 读取所有256个输出 - 每次都完整等待
        for (i = 0; i < 256; i = i + 1) begin
            load_addr = i[7:0];
            @(posedge clk);  // 周期1：设置地址
            @(posedge clk);  // 周期2：RAM读取
            @(posedge clk);  // 周期3：输出寄存器稳定
            
            actual_output[i] = data_out;
            
            // 显示前16个
            if (i < 16) begin
                $display("    Output[%3d] = %4d", i, actual_output[i]);
            end
        end
        $display("    ...");
        $display("    (Total 256 outputs captured)\n");


        
        // ========== 阶段6：验证结果 ==========
        $display("[Phase 6] Verification:");
        
        min_val = actual_output[0];
        max_val = actual_output[0];
        all_zero = 1;
        
        for (i = 0; i < 256; i = i + 1) begin
            if (actual_output[i] != 0) all_zero = 0;
            if (actual_output[i] < min_val) min_val = actual_output[i];
            if (actual_output[i] > max_val) max_val = actual_output[i];
        end
        
        if (all_zero) begin
            $display("  ? ERROR: All outputs are zero!");
            $display("    Possible issues:");
            $display("    - Bank selection logic error");
            $display("    - Address routing problem");
            $display("    - RAM read timing issue");
        end else begin
            $display("  ? Non-zero outputs detected");
            $display("    Output range: [%d, %d]", min_val, max_val);
            
            // ? 验证前3个数据的一致性
            if (dut.output_from_bank1) begin
                if (actual_output[0] == dut.ram_bank1.ram[0])
                    $display("  ? Output[0] matches Bank1[0] (%d)", actual_output[0]);
                else
                    $display("  ? Output[0] mismatch! Expected %d, got %d", 
                             dut.ram_bank1.ram[0], actual_output[0]);
                             
                if (actual_output[1] == dut.ram_bank1.ram[1])
                    $display("  ? Output[1] matches Bank1[1] (%d)", actual_output[1]);
                else
                    $display("  ? Output[1] mismatch! Expected %d, got %d", 
                             dut.ram_bank1.ram[1], actual_output[1]);
                             
                if (actual_output[2] == dut.ram_bank1.ram[2])
                    $display("  ? Output[2] matches Bank1[2] (%d)", actual_output[2]);
                else
                    $display("  ? Output[2] mismatch! Expected %d, got %d", 
                             dut.ram_bank1.ram[2], actual_output[2]);
            end else begin
                if (actual_output[0] == dut.ram_bank0.ram[0])
                    $display("  ? Output[0] matches Bank0[0] (%d)", actual_output[0]);
                else
                    $display("  ? Output[0] mismatch! Expected %d, got %d", 
                             dut.ram_bank0.ram[0], actual_output[0]);
                             
                if (actual_output[1] == dut.ram_bank0.ram[1])
                    $display("  ? Output[1] matches Bank0[1] (%d)", actual_output[1]);
                else
                    $display("  ? Output[1] mismatch! Expected %d, got %d", 
                             dut.ram_bank0.ram[1], actual_output[1]);
                             
                if (actual_output[2] == dut.ram_bank0.ram[2])
                    $display("  ? Output[2] matches Bank0[2] (%d)", actual_output[2]);
                else
                    $display("  ? Output[2] mismatch! Expected %d, got %d", 
                             dut.ram_bank0.ram[2], actual_output[2]);
            end
        end
        
        // ========== 阶段7：信号追踪 ==========
        $display("\n[Phase 7] Signal Trace (address 0):");
        load_addr = 8'd0;
        repeat(3) @(posedge clk);
        
        $display("  load_addr        = %d", load_addr);
        $display("  bank0_addr_a     = %d", dut.bank0_addr_a);
        $display("  bank1_addr_a     = %d", dut.bank1_addr_a);
        $display("  bank0_dout_a     = %d", dut.bank0_dout_a);
        $display("  bank1_dout_a     = %d", dut.bank1_dout_a);
        $display("  data_out_comb    = %d", dut.data_out_comb);
        $display("  data_out (reg)   = %d", data_out);
        
        $display("\n========================================");
        $display("  Test Completed");
        $display("========================================");
        
        #100;
        $finish;
    end
    
    // 超时保护
    initial begin
        #500000;
        $display("\n? TIMEOUT: Simulation exceeded 500us");
        $finish;
    end
    
    // 波形记录
    initial begin
        $dumpfile("ntt_debug.vcd");
        $dumpvars(0, tb_ntt_improved);
    end
    
endmodule
