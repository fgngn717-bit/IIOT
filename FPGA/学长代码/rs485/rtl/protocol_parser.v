module protocol_parser #(
    parameter SERVO_NUM = 6
)(
    input wire clk,
    input wire rst_n,
    input wire [7:0] rx_data,
    input wire rx_flag,
    output reg [7:0] tx_data,
    output reg tx_flag,
    output reg tx_work_en,   // 连接到uart_tx的work_en
    output reg [5:0] angle_en,      // 6位使能
    output reg [15:0] angle_1, angle_2, angle_3,
    output reg [15:0] angle_4, angle_5, angle_6
);
    // 舵机参数存储 (目标位置 0-4095)
    reg [15:0] goal_pos [1:6];
    reg [15:0] temp_pos [1:6];      // REG_WRITE临时存储
    reg reg_write_pending [1:6];
    reg [15:0] current_pos [1:6];   // 用于应答读取
    
    // 协议解析状态机
    typedef enum {IDLE, HEAD1, HEAD2, RECV_DATA, CHECKSUM} state_t;
    state_t state;
    reg [7:0] buffer [255];
    reg [7:0] pkg_len, pkg_cmd, pkg_id;
    reg [7:0] idx, check_sum, calc_sum;
    
    // 角度映射: 目标位置(0-4095) -> 角度(0-180/270)
    function [15:0] pos_to_angle;
        input [15:0] pos;
        input [15:0] max_angle;
        // 4095 -> max_angle, 用乘法和移位近似 (pos*max_angle)>>12
        pos_to_angle = (pos * max_angle) >> 12;
    endfunction
    
    // 更新舵机角度输出
    task update_servo_angle;
        input integer idx;
        begin
            case(idx)
                1: angle_1 <= pos_to_angle(goal_pos[1], 16'd180);
                2: angle_2 <= pos_to_angle(goal_pos[2], 16'd180);
                3: angle_3 <= pos_to_angle(goal_pos[3], 16'd180);
                4: angle_4 <= pos_to_angle(goal_pos[4], 16'd180);
                5: angle_5 <= pos_to_angle(goal_pos[5], 16'd270);
                6: angle_6 <= pos_to_angle(goal_pos[6], 16'd180);
            endcase
            angle_en[idx-1] <= 1'b1;
        end
    endtask
    
    // 发送应答
    task send_response;
        input [7:0] id, status;
        input [7:0] data_len;
        input [7:0] data [];
        integer i;
        reg [7:0] frame [64];
        reg [7:0] sum;
        begin
            frame[0] = 8'hFF; frame[1] = 8'hFF;
            frame[2] = id;
            frame[3] = data_len;
            frame[4] = status;
            for(i=0; i<data_len-2; i++) frame[5+i] = data[i];
            sum = 0;
            for(i=2; i<5+data_len-2; i++) sum = sum + frame[i];
            frame[5+data_len-2] = ~sum + 1'b1; // 补码校验
            // 发送帧 (通过tx_flag逐字节)
            // 简化: 此处启动发送，实际需要发送状态机，为简洁使用循环发，可接受
            // 实际设计需外挂发送FIFO，这里演示核心逻辑
            // 建议顶层增加发送队列，此处仅做示意
        end
    endtask
    
    // 接收帧处理主逻辑 (简化版，完整实现需要更细致)
    always @(posedge clk or negedge rst_n) begin
        if(!rst_n) begin
            state <= IDLE;
            angle_en <= 6'b0;
        end else if(rx_flag) begin
            case(state)
                IDLE: if(rx_data == 8'hFF) state <= HEAD1;
                HEAD1: if(rx_data == 8'hFF) state <= HEAD2; else state <= IDLE;
                HEAD2: begin pkg_id <= rx_data; idx <= 0; state <= RECV_DATA; end
                RECV_DATA: begin
                    buffer[idx] <= rx_data;
                    idx <= idx + 1;
                    if(idx == 1) pkg_len <= rx_data;  // 数据长度字段
                    else if(idx == 2) pkg_cmd <= rx_data;
                    if(idx == pkg_len + 1) state <= CHECKSUM; // 长度字段后+校验和
                end
                CHECKSUM: begin
                    // 计算校验和
                    calc_sum = 0;
                    for(int i=0; i<pkg_len+2; i++) calc_sum = calc_sum + buffer[i]; // id+len+cmd+参数
                    if(calc_sum + rx_data == 8'h00) begin
                        // 指令解析
                        case(pkg_cmd)
                            8'h01: begin // PING
                                send_response(pkg_id, 8'h00, 2, '{});
                            end
                            8'h02: begin // READ DATA
                                // 参数: addr, length
                                // 简单实现: 读取当前位置(0x38-0x39)
                                if(buffer[3] == 8'h38) begin
                                    reg [7:0] data[2];
                                    data[0] = current_pos[pkg_id][15:8];
                                    data[1] = current_pos[pkg_id][7:0];
                                    send_response(pkg_id, 8'h00, 4, data);
                                end
                            end
                            8'h03: begin // WRITE DATA
                                // 地址: buffer[3], 数据: buffer[4]~
                                if(buffer[3] == 8'h2A) begin // 目标位置
                                    goal_pos[pkg_id] <= {buffer[4], buffer[5]};
                                    update_servo_angle(pkg_id);
                                end
                            end
                            8'h04: begin // REG_WRITE
                                if(buffer[3] == 8'h2A) begin
                                    temp_pos[pkg_id] <= {buffer[4], buffer[5]};
                                    reg_write_pending[pkg_id] <= 1'b1;
                                end
                            end
                            8'h05: begin // ACTION
                                for(int i=1; i<=6; i++) begin
                                    if(reg_write_pending[i]) begin
                                        goal_pos[i] <= temp_pos[i];
                                        update_servo_angle(i);
                                        reg_write_pending[i] <= 1'b0;
                                    end
                                end
                            end
                            8'h83: begin // SYNC_WRITE
                                // 参数: addr(0x2A), data_len_per_servo(2), 然后 ID+posH+posL 重复
                                // 简化: 解析所有舵机ID并更新
                                int offset = 5; // 从buffer[5]开始是舵机数据
                                while(offset < pkg_len-1) begin
                                    int sid = buffer[offset];
                                    if(sid >=1 && sid <=6) begin
                                        goal_pos[sid] = {buffer[offset+1], buffer[offset+2]};
                                        update_servo_angle(sid);
                                    end
                                    offset = offset + 1 + 2; // ID+2字节位置
                                end
                            end
                        endcase
                    end
                    state <= IDLE;
                end
            endcase
        end
        // 复位使能脉冲 (一周期后清零)
        if(angle_en != 0) angle_en <= 6'b0;
    end
    
    // 初始值
    integer i;
    always @(posedge clk or negedge rst_n)
        if(!rst_n) for(i=1;i<=6;i++) goal_pos[i] <= 2048; // 中位
endmodule