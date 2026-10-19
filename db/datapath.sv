module datapath (
    input [31:0] seed_data,
    input [31:0] s0,
    input [31:0] s1,
    input [31:0] s2,
    input [31:0] s3,
    input request_ready,
    input seed_ready,
    input result_valid,
    input en0,
    input en1,
    input en2,
    input en3,
    input c1,
    input c2,
    input commit_state_sel,
    input add_sel,
    input reseed,
    output seed_zero,
    output [31:0] result,
);

wire [31:0] seed_data_tmp;
reg [31:0] s0_tmp;
reg [31:0] s1_tmp;
reg [31:0] s2_tmp;
reg [31:0] s3_tmp;
reg [31:0] t;
reg [31:0] s1_prod5;
wire [31:0] res_rotl_9;
wire [31:0] res_adder;
wire [31:0] res_mux_c1_1;
wire [31:0] res_mux_c1_2;
wire [31:0] s1_rotl2;
wire [31:0] s1_rotl3;
reg [31:0] s1_rotl7;


// multiplexer che selezionano seed_data (se facciamo reseed o partiamo a freddo) oppure il prossimo stato interno
mux mux_input_s0 (
    .a (seed_data),
    .b (s0_tmp),
    .sel (commit_state_sel),
    .c (seed_data_tmp)
);

mux mux_input_s1 (
    .a (seed_data),
    .b (s1_tmp),
    .sel (commit_state_sel),
    .c (seed_data_tmp)
);

mux mux_input_s2 (
    .a (seed_data),
    .b (s2_tmp),
    .sel (commit_state_sel),
    .c (seed_data_tmp)
);

mux mux_input_s3 (
    .a (seed_data),
    .b (s3_tmp),
    .sel (commit_state_sel),
    .c (seed_data_tmp)
);

// registri di stato
register s0_r0 (
    .clk (clk),
    .rst_n (rst_n),
    .we (en0),
    .data (seed_data_tmp),
    .out (s0)
);
register s1_r1 (
    .clk (clk),
    .rst_n (rst_n),
    .we (en1),
    .data (seed_data_tmp),
    .out (s1)
);
register s2_r2 (
    .clk (clk),
    .rst_n (rst_n),
    .we (en2),
    .data (seed_data_tmp),
    .out (s2)
);
register s3_r3(
    .clk (clk),
    .rst_n (rst_n),
    .we (en3),
    .data (seed_data_tmp),
    .out (s3)
);

//controllo seed

always_comb begin 
    seed_zero =  (s0 | s1 | s2 | seed_data) == 32'd0;
end

// ciclo 1

rotl rotl_2(
    .x (res_mux_c1_1),
    .n (5'd2),
    .result (s1_rotl2)
);
rotl rotl_3(
    .x (res_mux_c1_1),
    .n (5'd3),
    .result (s1_rotl7_rotl3)
);
rotl rotl_7(

);

rotl rotl_9(
    .x (s1),
    .n (5'd9),
    .result (res_rotl_9)
)

mux mux_c1_1(
    .a (s1_rotl7),
    .b (s1),
    .sel (add_sel),
    .c (res_mux_c1_1)
)
mux mux_c1_2(
    .a (s1_rotl7),
    .b (s1_rotl2), //shift logico 2
    .sel (add_sel),
    .c (res_mux_c1_2)
)

adder adder(
   .a (res_mux_c1_1),
   .b (res_mux_c1_2),
   .c (res_adder)
);

register prod5 (
    .clk (clk),
    .rst_n (rst_n),
    .we (c1),
    .data (res_adder),
    .out (s1_prod5)
);
register t (
    .clk (clk),
    .rst_n (rst_n),
    .we (c1),
    .data (res_rotl_9),
    .out (t)
);

// registri dei valori intermedi nel ciclo 2
register tmp_r0 (
    .clk (clk),
    .rst_n (rst_n),
    .we (c2),
    .data (seed_data_tmp),
    .out (s0_tmp)
);
register tmp_r1 (
    .clk (clk),
    .rst_n (rst_n),
    .we (c2),
    .data (seed_data_tmp),
    .out (s1_tmp)
);
register tmp_r2 (
    .clk (clk),
    .rst_n (rst_n),
    .we (c2),
    .data (seed_data_tmp),
    .out (s2_tmp)
);
register tmp_r3(
    .clk (clk),
    .rst_n (rst_n),
    .we (c2),
    .data (seed_data_tmp),
    .out (s3_tmp)
);


endmodule;