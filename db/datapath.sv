module datapath (
    input clk,
    input rst_n,
    input [31:0] seed_data,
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
    input selector,
    input reseed,
    output seed_zero,
    output [31:0] s0,
    output [31:0] s1,
    output [31:0] s2,
    output [31:0] s3,
    output [31:0] result
);

//LOAD_SEED
wire [31:0] seed0_data_tmp;
wire [31:0] seed1_data_tmp;
wire [31:0] seed2_data_tmp;
wire [31:0] seed3_data_tmp;

// ciclo 1
wire [31:0] shift9;
wire [31:0] res_adder;
wire [31:0] res_mux_c1_1;
wire [31:0] res_mux_c1_2;
wire [31:0] shift2;
wire [31:0] shift3;
reg [31:0] t;
wire [31:0] s1_prod5;

//ciclo 2
wire [31:0] s1_rotl7;
wire [31:0] s0_tmp;
wire [31:0] s1_tmp;
wire [31:0] s2_tmp;
wire [31:0] s3_tmp;
wire [31:0] s0_in_tmp;
wire [31:0] s1_in_tmp;
wire [31:0] s2_in_tmp;
wire [31:0] s3_in_tmp;

// multiplexer che selezionano seed_data (se facciamo reseed o partiamo a freddo) oppure il prossimo stato interno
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

// registri di stato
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

//controllo seed

assign seed_zero = (s0 | s1 | s2 | s3) == 32'd0;

// ciclo 1

always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
        t <= 32'd0;
    else if (c1)
        t <= s1 << 5'd9;
end

assign shift2 = s1 << 5'd2; // shift per fare s1*5 => (X << 2 ) + X
assign shift9 = s1 << 5'd9;
assign shift3 = s1_rotl7 << 5'd3; //shift per fare ROTL32(s1 * 5, 7) * 9 => (X <<3 ) + X


mux mux_c1_1(
    .a (s1_rotl7), 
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

//ciclo 2

rotl rotl7(
    .x (s1_prod5),
    .n (5'd7),
    .result (s1_rotl7)
);

// Logica sequenziale con stati aggiornati per ogni passo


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


// registri dei valori intermedi nel ciclo 2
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

//ciclo 3

register result_r (
    .clk (clk),
    .rst_n (rst_n),
    .we (commit_state_sel),
    .data (res_adder),
    .out (result)
);



endmodule