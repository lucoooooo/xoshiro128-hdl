module xoshiro128(

    input[31:0] seed_data,
    input clk,
    input rst_n,
    input reseed,
    input seed_valid,
    input request_valid,
    input result_ready,

    output result_valid,
    output seed_ready,
    output request_ready,
    output seed_error,
    output[31:0] result_data,
    output busy
);
    //signal generated in datapath for seed_error
    wire seed_zero;

    //write enable for internal state register
    wire en0;
    wire en1;
    wire en2;
    wire en3;

    //write enable for intermediate register of the fsm operative stages
    wire c1;
    wire c2;
    wire commit_state_sel;

    wire selector; //selector of mux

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
        .result_ready (result_ready),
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
        .en0 (en0),
        .en1 (en1),
        .en2 (en2),
        .en3 (en3),
        .c1 (c1),
        .c2 (c2),
        .commit_state_sel (commit_state_sel),
        .selector (selector),
        .seed_zero (seed_zero),
        .result (result_data)
    );

endmodule