module xoshiro128(
    input[31:0] seed_data,
    input clk,
    input rst_n,
    input reseed,
    input seed_valid,
    input request_valid,
    input result_valid,
    output seed_ready,
    output request_ready,
    output result_ready,
    output seed_error,
    output[31:0] result_data,
    output busy
);
    //segnali vari
    wire seed_zero;

    //enable registri di stato interni
    wire en0;
    wire en1;
    wire en2;
    wire en3;

    // registri di stato interni 4x32 [seed da 128 bit]
    
    wire [31:0]s0;
    wire [31:0]s1;
    wire [31:0]s2;
    wire [31:0]s3;

    //enable non mi ricordo di cosa :)
    wire c1;
    wire c2;
    wire commit_state_sel;

    wire selector; //select mux dell'adder

    //control unit
    control_unit cu (
        .clk (clk),
        .rst_n (rst_n),
        .seed_valid (seed_valid),
        .request_valid (request_valid),
        .reseed (reseed),
        .seed_zero (seed_zero),
        .request_ready (request_ready),
        .seed_ready (seed_ready),
        .result_valid (result_valid),
        .busy (busy),
        .en0 (en0),
        .en1 (en1),
        .en2 (en2),
        .en3 (en3),
        .c1 (c1),
        .c2 (c2),
        .commit_state_sel (commit_state_sel),
        .seed_error (seed_error),
        .selector (selector)
    );

    //datapath
    datapath dp (
        .clk (clk),
        .rst_n (rst_n),
        .seed_data (seed_data),
        .request_ready (request_ready),
        .seed_ready (seed_ready),
        .result_valid (result_valid),
        .result_ready (result_ready),
        .en0 (en0),
        .en1 (en1),
        .en2 (en2),
        .en3 (en3),
        .c1 (c1),
        .c2 (c2),
        .commit_state_sel (commit_state_sel),
        .selector (selector),
        .reseed (reseed),
        .seed_zero (seed_zero),
        .s0 (s0),
        .s1 (s1),
        .s2 (s2),
        .s3 (s3),
        .result (result_data)
    );

endmodule