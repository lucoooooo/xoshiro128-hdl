module xoshiro128_tb;

    // Inputs
    reg clk = 1'b0;
    reg rst_n = 1'b0;
    reg seed_valid = 1'b0;
    reg request_valid = 1'b0;
    reg reseed = 1'b0;
    reg [31:0] seed_data;
    reg result_ready = 1'b0;
    reg [31:0] seeds[8];

    // Outputs
    wire result_valid;
    wire seed_ready;
    wire request_ready;
    wire seed_error;
    wire [31:0] result_data;
    wire busy;


    always #5 clk = ~clk;

    xoshiro128 DUT (
        .clk(clk),
        .rst_n(rst_n),
        .seed_valid(seed_valid),
        .request_valid(request_valid),
        .reseed(reseed),
        .seed_data(seed_data),
        .result_ready(result_ready),
        .result_valid(result_valid),
        .seed_ready(seed_ready),
        .request_ready(request_ready),
        .seed_error(seed_error),
        .result_data(result_data),
        .busy(busy)
    );

    initial #14.5 rst_n = 1'b1;

    initial begin

        $readmemh("modelsim/tv/seeds.hex", seeds);

        #15

        // Inserimento dei seed: x00000001, x00000002, x00000003, x00000004
        for (int i = 0; i < 4; i++) begin
            wait(seed_ready) @ (posedge clk);
            seed_data = seeds[i];
            seed_valid = 1'b1;
        end

        @ (posedge clk);
        seed_valid = 1'b0;


        // Test 1: check primi 6 output -> SUPERATO
        for (int i = 0; i < 6; i++) begin
            wait (request_ready) @ (posedge clk);
            request_valid = 1'b1;
            wait (result_valid) @ (posedge clk);
            result_ready = 1'b1;
            $display("Result %0d: %h", i, result_data);
        end

        @ (posedge clk);
        request_valid = 1'b0;


        // Test 2 e 3: reseed con inserimento di seed nullo -> SUPERATO

        reseed = 1'b1;

        for (int i = 0; i < 4; i++) begin
            wait(seed_ready) @ (posedge clk);
            seed_data = 32'h00000000;
            seed_valid = 1'b1;
        end

        @ (posedge clk);
        seed_valid = 1'b0;
        reseed = 1'b0;

        wait (seed_error) @ (posedge clk);

        $display("Seed error: %b", seed_error);


        // Test 4: output backpressure -> TODO

        // Test 5: arithmetic overflow -> TODO

        // Test 6: reset during every operating phase -> TODO

        // Test 7: several consecutive requests -> TODO
        
        for (int i = 4; i < 8; i++) begin
            wait(seed_ready) @ (posedge clk);
            seed_data = seeds[i];
            seed_valid = 1'b1;
        end

        @ (posedge clk);
        seed_valid = 1'b0;

        for (int i = 0; i < 50; i++) begin
            wait (request_ready) @ (posedge clk);
            request_valid = 1'b1;
            wait (result_valid) @ (posedge clk);
            result_ready = 1'b1;
            $display("Result %0d: %h", i, result_data);
        end

        @ (posedge clk);
        request_valid = 1'b0;
        
        $stop;
        
    end







endmodule