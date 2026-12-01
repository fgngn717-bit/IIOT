`timescale  1ns/1ns
module   td_beep();
    reg    sys_clk;
    reg    sys_rst_n;
    wire    beep;

initial
    begin
    sys_clk = 1'b1;
    sys_rst_n <= 1'b0;
    #20
    sys_rst_n <= 1'b1;
    end

always  # 10  sys_clk = ~sys_clk;

beep  
#(
     .cnt_max (25'd24),
     .Do    (18'd190839),
     .Re    (18'd170067),
     .Mi    (18'd151514),
     .Fa    (18'd143265),
     .So    (18'd127550),
     .La    (18'd113635),
     .Xi    (18'd101213)
)
beep_inst
(
     .sys_clk       (sys_clk),
     .sys_rst_n     (sys_rst_n),

     .beep          (beep)
);

endmodule