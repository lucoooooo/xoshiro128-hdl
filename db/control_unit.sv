module control_unit(
    input clk,
    input rts_n,
    input seed_valid,
    input request_valid,
    input reseed,
    input seed_zero,
    output request_ready,
    output seed_ready,
    output result_valid,
    output busy,
    output en0,
    output en1,
    output en2,
    output en3,
    output c1,
    output c2,
    output commit_state,
    output seed_error,
    output add_sel,
);

endmodule;

