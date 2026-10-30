module datapath (
    input clk,
    input rst_n,
    input [31:0] seed_data,
    input en0,
    input en1,
    input en2,
    input en3,
    input c1,
    input c2,
    input commit_state_sel,
    input selector,
    output seed_zero,
    output [31:0] result
);

// wire LOAD_SEED
wire [31:0] seed0_data_tmp;
wire [31:0] seed1_data_tmp;
wire [31:0] seed2_data_tmp;
wire [31:0] seed3_data_tmp;

wire [31:0]s0;
wire [31:0]s1;
wire [31:0]s2;
wire [31:0]s3;

// wire STAGE_1
wire [31:0] shift9;
wire [31:0] res_adder;
wire [31:0] res_mux_c1_1;
wire [31:0] res_mux_c1_2;
wire [31:0] shift2;
wire [31:0] shift3;
reg [31:0] t;
wire [31:0] s1_prod5;

// wire STAGE_2
wire [31:0] res_rotl7;
wire [31:0] s1rotl7;
wire [31:0] s0_tmp;
wire [31:0] s1_tmp;
wire [31:0] s2_tmp;
wire [31:0] s3_tmp;
wire [31:0] s0_in_tmp;
wire [31:0] s1_in_tmp;
wire [31:0] s2_in_tmp;
wire [31:0] s3_in_tmp;

// mux that select seed_data (if we are doing reseed or if we are in a cold start) or the next internal state
mux mux_input_s0 (
    .a (seed_data),
    .b (s0_tmp),
    .sel (commit_state_sel),
    .c (seed0_data_tmp)
);

mux mux_input_s1 (
    .a (seed_data),
    .b (s1_tmp),
    .sel (commit_state_sel),
    .c (seed1_data_tmp)
);

mux mux_input_s2 (
    .a (seed_data),
    .b (s2_tmp),
    .sel (commit_state_sel),
    .c (seed2_data_tmp)
);

mux mux_input_s3 (
    .a (seed_data),
    .b (s3_tmp),
    .sel (commit_state_sel),
    .c (seed3_data_tmp)
);

// seed register
register s0_r0 (
    .clk (clk),
    .rst_n (rst_n),
    .we (en0),
    .data (seed0_data_tmp),
    .out (s0)
);
register s1_r1 (
    .clk (clk),
    .rst_n (rst_n),
    .we (en1),
    .data (seed1_data_tmp),
    .out (s1)
);
register s2_r2 (
    .clk (clk),
    .rst_n (rst_n),
    .we (en2),
    .data (seed2_data_tmp),
    .out (s2)
);
register s3_r3(
    .clk (clk),
    .rst_n (rst_n),
    .we (en3),
    .data (seed3_data_tmp),
    .out (s3)
);

//check seed_zero

assign seed_zero = (s0 | s1 | s2 | s3) == 32'd0;

// STAGE_1

assign shift2 = s1 << 5'd2; // s1*5 => (X << 2 ) + X
assign shift9 = s1 << 5'd9;
assign shift3 = s1rotl7 << 5'd3; // ROTL32(s1 * 5, 7) * 9 => (X <<3 ) + X


mux mux_c1_1(
    .a (s1rotl7), 
    .b (s1),
    .sel (selector),
    .c (res_mux_c1_1)
);
mux mux_c1_2(
    .a (shift3), // ROTL32(s1 * 5, 7) * 9
    .b (shift2), // s1 * 5
    .sel (selector),
    .c (res_mux_c1_2)
);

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
register t_reg (
    .clk (clk),
    .rst_n (rst_n),
    .we (c1),
    .data (shift9),
    .out (t)
);


// STAGE_2

rotl rotl7(
    .x (s1_prod5),
    .n (5'd7),
    .result (res_rotl7)
);

register reg_s1rotl7(
    .clk (clk),
    .rst_n (rst_n),
    .we (c2),
    .data (res_rotl7),
    .out(s1rotl7)
);

// next internal seed state logic

wire [31:0] s2_n;
wire [31:0] s3_n;


assign s2_n = s2 ^ s0;
assign s3_n = s3 ^ s1;
assign s1_in_tmp = s1 ^ s2_n;
assign s0_in_tmp = s0 ^ s3_n;
assign s2_in_tmp = s2_n ^ t;

rotl rotl11(
    .x (s3_n),
    .n (5'd11),
    .result (s3_in_tmp)
);


// intermediate register for seed in STAGE_2
register tmp_r0 (
    .clk (clk),
    .rst_n (rst_n),
    .we (c2),
    .data (s0_in_tmp),
    .out (s0_tmp)
);
register tmp_r1 (
    .clk (clk),
    .rst_n (rst_n),
    .we (c2),
    .data (s1_in_tmp),
    .out (s1_tmp)
);
register tmp_r2 (
    .clk (clk),
    .rst_n (rst_n),
    .we (c2),
    .data (s2_in_tmp),
    .out (s2_tmp)
);
register tmp_r3(
    .clk (clk),
    .rst_n (rst_n),
    .we (c2),
    .data (s3_in_tmp),
    .out (s3_tmp)
);

// STAGE_3

register result_r (
    .clk (clk),
    .rst_n (rst_n),
    .we (commit_state_sel),
    .data (res_adder),
    .out (result)
);



endmodule