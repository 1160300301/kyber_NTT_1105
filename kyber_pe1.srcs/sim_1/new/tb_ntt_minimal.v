`timescale 1ns/1ps

// 最小化测试：只测试单个蝴蝶操作
module tb_ntt_minimal();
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
        $display("=== Minimal Debug Test ===");
        
        rst = 1;
        start_ntt = 0;
        load_data = 0;
        load_addr = 0;
        data_in = 0;
        
        #100 rst = 0;
        #50;
        
        // 加载简单数据：前256个位置都是递增的
        $display("Loading simple data: 0, 1, 2, 3, ..., 255");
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
        
        // 监控前20个周期
        $display("\nMonitoring first 20 cycles:");
        $display("Cycle | processing | stage | btf_idx | addr_a | addr_b | read_a | read_b | twiddle | E_out | O_out");
        $display("------|------------|-------|---------|--------|--------|--------|--------|---------|-------|------");
        
        for (i = 0; i < 30; i = i + 1) begin
            @(posedge clk);
            $display("%5d | %10b | %5d | %7d | %6d | %6d | %6d | %6d | %7d | %5d | %5d",
                     i,
                     dut.processing,
                     dut.stage,
                     dut.butterfly_idx,
                     dut.addr_a,
                     dut.addr_b,
                     dut.read_data_a,
                     dut.read_data_b,
                     dut.twiddle,
                     dut.btf_E,
                     dut.btf_O);
        end
        
        // 等待完成
        $display("\nWaiting for completion...");
        wait(done);
        $display("Done signal asserted!");
        
        // 读取结果
        #100;
        $display("\nReading results (first 20):");
        for (i = 0; i < 20; i = i + 1) begin
            @(posedge clk);
            load_addr = i;
            @(posedge clk);
            #1;
            $display("  out[%3d] = %4d", i, data_out);
        end
        
        #100;
        $finish;
    end
    
    initial begin
        #100000;
        $display("TIMEOUT!");
        $finish;
    end
    
endmodule