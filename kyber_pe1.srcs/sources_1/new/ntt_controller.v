// ntt_controller.v - 完整修复版
module ntt_controller(
    input clk,
    input rst,
    input start_ntt,
    input start_intt,
    input load_data,              // 新增
    output reg [2:0] stage,
    output reg [6:0] butterfly_idx,
    output reg CT_mode,
    output reg processing,
    output reg done,
    // 新增 bank 控制
    output wire write_bank0,
    output wire write_bank1,
    output wire read_bank0,
    output wire read_bank1
);
    reg [9:0] counter;
    reg is_ntt;
    
    // Bank 切换逻辑（组合逻辑）
    assign read_bank0  = processing & ~stage[0];
    assign read_bank1  = processing & stage[0];
    assign write_bank0 = load_data | (processing & stage[0]);
    assign write_bank1 = processing & ~stage[0];
    
    initial begin
        stage = 0;
        butterfly_idx = 0;
        counter = 0;
        processing = 0;
        done = 0;
        CT_mode = 0;
        is_ntt = 0;
    end
    
    always @(posedge clk) begin
        if (rst) begin
            stage <= 3'd0;
            butterfly_idx <= 7'd0;
            counter <= 10'd0;
            processing <= 1'b0;
            done <= 1'b0;
            CT_mode <= 1'b0;
            is_ntt <= 1'b0;
        end else begin
            if (start_ntt && !processing && !done) begin
                processing <= 1'b1;
                done <= 1'b0;
                counter <= 10'd0;
                stage <= 3'd0;
                butterfly_idx <= 7'd0;
                CT_mode <= 1'b1;
                is_ntt <= 1'b1;
            end else if (start_intt && !processing && !done) begin
                processing <= 1'b1;
                done <= 1'b0;
                counter <= 10'd0;
                stage <= 3'd6;
                butterfly_idx <= 7'd0;
                CT_mode <= 1'b0;
                is_ntt <= 1'b0;
            end else if (processing && !done) begin
                counter <= counter + 10'd1;
                
                if (counter[1:0] == 2'b10) begin
                    if (butterfly_idx == 7'd127) begin
                        butterfly_idx <= 7'd0;
                        
                        if (is_ntt) begin
                            if (stage == 3'd6) begin
                                processing <= 1'b0;
                                done <= 1'b1;
                            end else begin
                                stage <= stage + 3'd1;
                            end
                        end else begin
                            if (stage == 3'd0) begin
                                processing <= 1'b0;
                                done <= 1'b1;
                            end else begin
                                stage <= stage - 3'd1;
                            end
                        end
                    end else begin
                        butterfly_idx <= butterfly_idx + 7'd1;
                    end
                end
            end
        end
    end
endmodule
