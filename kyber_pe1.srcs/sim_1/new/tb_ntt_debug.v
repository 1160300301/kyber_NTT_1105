`timescale 1ns/1ps

module tb_ntt_debug();
    reg clk, rst;
    reg start_ntt;
    reg load_data;
    reg [7:0] load_addr;
    reg [11:0] data_in;
    wire [11:0] data_out;
    wire done;
    
    integer i;
    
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
    
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end
    
    initial begin
        $display("=== Enhanced Debug Test ===");
        
        rst = 1;
        start_ntt = 0;
        load_data = 0;
        load_addr = 0;
        data_in = 0;
        
        #100 rst = 0;
        #50;
        
        // 加载简单数据
        $display("Loading data: 0, 1, 2, ..., 255");
        load_data = 1;
        for (i = 0; i < 256; i = i + 1) begin
            @(posedge clk);
            load_addr = i;
            data_in = i;
        end
        @(posedge clk);
        load_data = 0;
        
        #50;
        
        // 启动NTT
        $display("\nStarting NTT...");
        @(posedge clk);
        start_ntt = 1;
        @(posedge clk);
        start_ntt = 0;
        
        // 等待完成
        wait(done);
        $display("NTT Done!");
        
        #100;
        
        // ===== 关键调试：直接查看两个bank的内容 =====
        $display("\n=== CRITICAL DEBUG: Checking Both Banks ===");
        $display("final_stage = %d", dut.final_stage);
        $display("operation_done = %b", dut.operation_done);
        $display("stage = %d", dut.stage);
        $display("output_from_bank1 = %b", dut.output_from_bank1);
        
        $display("\nDirect Bank Contents (first 20 addresses):");
        $display("Addr | Bank0 | Bank1");
        $display("-----|-------|-------");
        
        for (i = 0; i < 20; i = i + 1) begin
            // 直接读取两个bank的RAM内容
            $display("%4d | %5d | %5d", 
                     i, 
                     dut.ram_bank0.ram[i],
                     dut.ram_bank1.ram[i]);
        end
        
        // ? 修改点1：测试通过data_out读取（使用load_addr控制地址）
        $display("\n=== Testing Output Path (via load_addr) ===");
        $display("Reading through data_out port:");
        
        for (i = 0; i < 20; i = i + 1) begin
            load_addr = i;        // ? 设置读取地址
            @(posedge clk);       // ? 等待一个时钟周期
            #1;                   // ? 等待组合逻辑稳定
            $display("  data_out[%3d] = %4d (bank0_dout_a=%4d, bank1_dout_a=%4d)", 
                     i, data_out, 
                     dut.bank0_dout_a,
                     dut.bank1_dout_a);
        end
        
        // ? 修改点2：验证输出逻辑
        $display("\n=== Checking Output Mux Logic ===");
        $display("load_data = %b", load_data);
        $display("operation_done = %b", dut.operation_done);
        $display("final_stage = %d", dut.final_stage);
        $display("final_stage[0] = %b", dut.final_stage[0]);
        $display("output_from_bank1 = %b", dut.output_from_bank1);
        $display("Expected: output_from_bank1 = operation_done & (final_stage == 6)");
        $display("         = %b & (%d == 6) = %b",
                 dut.operation_done, dut.final_stage,
                 dut.operation_done & (dut.final_stage == 3'd6));
        
        // ? 修改点3：完整读取所有256个输出（可选）
        $display("\n=== Reading All 256 Outputs ===");
        for (i = 0; i < 256; i = i + 1) begin
            load_addr = i;
            @(posedge clk);
            #1;
            // 只打印前10个和最后10个，避免输出过多
            if (i < 10 || i >= 246) begin
                $display("  Output[%3d] = %4d", i, data_out);
            end else if (i == 10) begin
                $display("  ... (outputs 10-245 omitted) ...");
            end
        end
        
        // ? 修改点4：验证地址选择逻辑
        $display("\n=== Verifying Address Selection Logic ===");
        load_addr = 8'd5;  // 设置一个测试地址
        @(posedge clk);
        #1;
        $display("When load_addr = 5:");
        $display("  bank0_addr_a = %d (should be 5)", dut.bank0_addr_a);
        $display("  bank1_addr_a = %d (should be 5)", dut.bank1_addr_a);
        $display("  bank0_dout_a = %d", dut.bank0_dout_a);
        $display("  bank1_dout_a = %d", dut.bank1_dout_a);
        $display("  data_out = %d (should equal bank1_dout_a)", data_out);
        
        #100;
        $finish;
    end
    
    initial begin
        #100000;
        $display("TIMEOUT!");
        $finish;
    end
    
endmodule
