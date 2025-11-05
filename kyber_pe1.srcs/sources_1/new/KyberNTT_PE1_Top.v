// KyberNTT_PE1_Top.v - 修复版本
module KyberNTT_PE1_Top(
    input clk,
    input rst,
    input start_ntt,
    input start_intt,
    input load_data,
    input [7:0] load_addr,
    input [11:0] data_in,
    output reg [11:0] data_out,  // 改为寄存器输出
    output done
);
    // 内部信号
    wire [2:0] stage;
    wire [6:0] butterfly_idx;
    wire CT_mode;
    wire processing;
    
    wire [7:0] addr_a, addr_b;
    wire [11:0] btf_E, btf_O;
    wire [11:0] twiddle;
    
    // Bank 0
    wire [11:0] bank0_dout_a, bank0_dout_b;
    wire [11:0] bank0_din_a, bank0_din_b;
    wire bank0_we_a, bank0_we_b;
    
    // Bank 1
    wire [11:0] bank1_dout_a, bank1_dout_b;
    wire [11:0] bank1_din_a, bank1_din_b;
    wire bank1_we_a, bank1_we_b;
    
    wire [11:0] read_data_a, read_data_b;
    
    // ? 修复1：使用寄存器保存最终状态
    reg [2:0] final_stage;
    reg operation_done;
    reg last_done;  // 新增：检测done的上升沿
    
    always @(posedge clk) begin
        if (rst) begin
            final_stage <= 3'd0;
            operation_done <= 1'b0;
            last_done <= 1'b0;
        end else begin
            last_done <= done;
            
            if (start_ntt || start_intt) begin
                operation_done <= 1'b0;
            end else if (done && !last_done) begin  // done的上升沿
                final_stage <= stage;
                operation_done <= 1'b1;
            end
        end
    end
    
    // Bank切换逻辑
    wire read_from_bank0 = processing & ~stage[0];
    wire write_to_bank1  = processing & ~stage[0];
    wire read_from_bank1 = processing & stage[0];
    wire write_to_bank0  = processing & stage[0];
    
    // Bank 0 控制
    assign bank0_we_a = load_data ? 1'b1 : write_to_bank0;
    assign bank0_we_b = write_to_bank0;
    assign bank0_din_a = load_data ? data_in : btf_E;
    assign bank0_din_b = btf_O;
    
    // Bank 1 控制
    assign bank1_we_a = write_to_bank1;
    assign bank1_we_b = write_to_bank1;
    assign bank1_din_a = btf_E;
    assign bank1_din_b = btf_O;
    
    // 读数据选择（处理阶段）
    assign read_data_a = read_from_bank0 ? bank0_dout_a : 
                         read_from_bank1 ? bank1_dout_a : 12'd0;
    assign read_data_b = read_from_bank0 ? bank0_dout_b : 
                         read_from_bank1 ? bank1_dout_b : 12'd0;
    
    // ? 修复2：改进地址选择逻辑
    wire [7:0] bank0_addr_a, bank0_addr_b;
    wire [7:0] bank1_addr_a, bank1_addr_b;
    
    // 地址选择：加载/读取时使用load_addr，处理时使用生成的地址
    assign bank0_addr_a = (load_data || operation_done) ? load_addr : addr_a;
    assign bank0_addr_b = addr_b;
    assign bank1_addr_a = operation_done ? load_addr : addr_a;
    assign bank1_addr_b = addr_b;
    
    // ? 修复3：使用寄存器输出，处理RAM读取延迟
    wire output_from_bank1 = operation_done && (final_stage == 3'd6);
    wire [11:0] data_out_comb;
    
    assign data_out_comb = load_data ? bank0_dout_a : 
                           output_from_bank1 ? bank1_dout_a : 
                           bank0_dout_a;
    
    always @(posedge clk) begin
        if (rst)
            data_out <= 12'd0;
        else
            data_out <= data_out_comb;
    end
    
    // 模块实例化
    ntt_controller ctrl(
        .clk(clk),
        .rst(rst),
        .start_ntt(start_ntt),
        .start_intt(start_intt),
        .load_data(load_data),  // 添加这个输入
        .stage(stage),
        .butterfly_idx(butterfly_idx),
        .CT_mode(CT_mode),
        .processing(processing),
        .done(done),
        .write_bank0(),
        .write_bank1(),
        .read_bank0(),
        .read_bank1()
    );
    
    address_generator addr_gen(
        .stage(stage),
        .butterfly_idx(butterfly_idx),
        .is_ntt(CT_mode),
        .addr_a(addr_a),
        .addr_b(addr_b)
    );
    
    twiddle_rom tw_rom(
        .addr(butterfly_idx),
        .twiddle(twiddle)
    );
    
    dual_port_ram #(.ADDR_WIDTH(8), .DATA_WIDTH(12)) ram_bank0 (
        .clk(clk),
        .addr_a(bank0_addr_a),
        .din_a(bank0_din_a),
        .we_a(bank0_we_a),
        .dout_a(bank0_dout_a),
        .addr_b(bank0_addr_b),
        .din_b(bank0_din_b),
        .we_b(bank0_we_b),
        .dout_b(bank0_dout_b)
    );
    
    dual_port_ram #(.ADDR_WIDTH(8), .DATA_WIDTH(12)) ram_bank1 (
        .clk(clk),
        .addr_a(bank1_addr_a),
        .din_a(bank1_din_a),
        .we_a(bank1_we_a),
        .dout_a(bank1_dout_a),
        .addr_b(bank1_addr_b),
        .din_b(bank1_din_b),
        .we_b(bank1_we_b),
        .dout_b(bank1_dout_b)
    );
    
    butterfly_unit btf(
        .clk(clk),
        .rst(rst),
        .CT_mode(CT_mode),
        .A(read_data_a),
        .B(read_data_b),
        .W(twiddle),
        .E(btf_E),
        .O(btf_O)
    );
    
endmodule