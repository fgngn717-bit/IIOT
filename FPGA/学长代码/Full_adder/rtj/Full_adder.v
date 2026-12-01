module Full_adder
(
    input   wire        in_1,
    input   wire        in_2,
    input   wire        cin,

    output    wire        sum,//输出sum
    output    wire        count//输出count
);

wire    h0_sum;
wire    h0_count;
wire    h1_count;

Half_adder Half_adder_inst0//调用第一个函数
(
        .in_1  (in_1),
        .in_2  (in_2),


        .sum   (h0_sum),
        .count  (h0_count)
);
Half_adder Half_adder_inst1//调用第2个函数
(
        .in_1  (cin),
        .in_2  (h0_sum),


        .sum   (sum),
        .count  (h1_count)
);
assign  count = ( h1_count| h0_count);//count输出为h1.count与h2.count或运算之后结果
endmodule//结束标志位