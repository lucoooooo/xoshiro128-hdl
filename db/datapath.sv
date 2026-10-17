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
    input commit_state,
    input add_sel,
    input reseed,
    output seed_zero,
    output [31:0] result,
);

endmodule;