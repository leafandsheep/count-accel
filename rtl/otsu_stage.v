// otsu_stage.v —— Otsu 自動門檻（一次處理一個灰階 i 的狀態機，每個 i 7 拍，共 1793 拍）
// 輸入：hist 的 256 格直方圖（h_addr → h_data 晚一拍）、灰階總和 S_total；輸出：門檻 t（保持到下次 start），done 為一拍脈衝。

module otsu_stage (
    input  wire        clk,
    input  wire        rst,
    input  wire        start,
    output reg  [7:0]  h_addr,
    input  wire [14:0] h_data,
    input  wire [21:0] S_total,
    output reg  [7:0]  t,
    output reg         done
);

    // TODO：照規格寫你的邏輯
    reg [2:0]state;
    reg [21:0] s0;
    reg [14:0] w0;
    reg [7:0] i;//蜀道第幾格
    reg [36:0] D_r;
    reg [73:0] D_sq;     // 37+37
    reg [73:0] UP_max;   // 存 D_sq，位寬跟著 D_sq
    reg [29:0] Down_max; // 存 w0*w1，15+15 bit
    reg [29:0] w01;      // W0*W1
    reg [103:0] lhs;     // D_sq*Down_max，74+30
    reg [103:0] rhs;     // w01*UP_max，30+74

    localparam IDLE=0, A=1, B=2, C=3, D=4, E=5, F=6, G=7;

    wire [21:0]s1 = S_total - s0;
    wire [14:0] w1 = 128*128-w0;
    
    always @(posedge clk ) begin
        if(rst||start)begin
            i<=0;
            
            if(start&&!rst) state<=A;
            else state<=0;
            s0<=0;
            w0<=0;    
            D_r<=0;
            D_sq<=0;
            UP_max<=0;
            Down_max<=1;
            done<=0;
            t<=0;
        end
        else begin
            case(state)
            IDLE: begin
                state<=IDLE;
                done<=0;
            end 
            A:begin
                h_addr<=i;
                state<=B;

            end
            B:begin
                state<=C;//等一拍 拿到h_data
            end

            C:begin
                s0<=s0+i*h_data;
                w0<=w0+h_data;
                
                

                state<=D;
            end
            D:begin
                D_r<=s1*w0-s0*w1;
                state<=E;
                w01<= w0*w1;
            end
            E:begin
                D_sq<=D_r*D_r;
                state<=F;
            end
            F:begin
                lhs<= D_sq*Down_max;
                rhs<= w01*UP_max;
                state<=G;
            end

            G:begin
                if(lhs>rhs)begin
                    
                   Down_max<=w01;
                   UP_max<=D_sq; 
                   t<=i;
                end
                if(i  ==255) begin
                    state<=IDLE;
                    done<=1;
                end
                
                else begin
                    state<=A;
                    i<=i+1;
                end
                
            end
            endcase
        end
    end




endmodule

