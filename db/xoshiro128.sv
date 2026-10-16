module xoshiro128(
    input[31:0] seed_data,
    input clk,
    input rst_n,
    input reseed,
    output seed_error,
    output[31:0] result,
    output busy,
);
    wire seed_valid = 1'b0;
    wire request_valid = 1'b0;
    wire seed_zero = 1'b0;
    wire request_ready = 1'b0;
    wire seed_ready = 1'b0;
    wire en0,en1,en2,en3;
    wire c1,c2,commit_state;
    wire add_sel;

    control_unit fsm (
        seed_valid (.seed_valid),
        request_valid (.request_valid),
        reseed (.reseed),
        seed_zero (.seed_zero)
        request_ready (.request_ready),
        seed_ready (.seed_ready)
        result_valid (.result_valid),
        busy (.busy),
        en0 (.en0),
        en1 (.en1),
        en2 (.en2),
        en3 (.en3),
        c1 (.c1),
        c2 (.c2),
        commit_state (.commit_state),
        seed_error (.seed_error),
        add_sel (.add_sel)
    );

    datapath datapath (

    );

endmodule;