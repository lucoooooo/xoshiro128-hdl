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
    reg [31:0] seeds_overflow[24];

    // Seed states
    wire [31:0] s0;
    wire [31:0] s1;
    wire [31:0] s2;
    wire [31:0] s3;
    wire [2:0] current_state;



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




    assign s0 = DUT.dp.s0;
    assign s1 = DUT.dp.s1;
    assign s2 = DUT.dp.s2;
    assign s3 = DUT.dp.s3;
    assign current_state = DUT.cu.current_state;

    initial #14.5 rst_n = 1'b1;



    initial begin

        $readmemh("tv/seeds.hex", seeds);

        #15

        // Loading seed: x00000001, x00000002, x00000003, x00000004
        for (int i = 0; i < 4; i++) begin
            wait(seed_ready) @ (posedge clk);
            seed_data = seeds[i];
            seed_valid = 1'b1;
        end

        @ (posedge clk);
        seed_valid = 1'b0;


        // Test 1: first six output from specs -> PASSED

        $display("-----TEST 1: CHECK FIRST 6 OUTPUTS-----");
        for (int i = 0; i < 6; i++) begin
            wait (request_ready) @ (posedge clk);
            request_valid = 1'b1;
            @ (posedge clk);
            request_valid = 1'b0;
            wait (result_valid) @ (posedge clk);
            result_ready = 1'b1;
            $display("Result %0d: %h", i, result_data);
            if (i == 0) begin
                $display("s0: %h, s1: %h, s2: %h, s3: %h", s0, s1, s2, s3);
            end
        end
        // Test 2 e 3: reseed & seed = 128'h0 -> PASSED

        $display("-----TEST 2 E 3: RESEED WITH ALL SEEDS = 0-----");
        reseed = 1'b1;
        $display("Stato corrente: %b", current_state);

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

        rst_n = 1'b0;
        #14.5 rst_n = 1'b1;

        // Test 4: output backpressure -> PASSED

        $display("-----TEST 4: OUTPUT BACKPRESSURE-----");

        for (int i = 0; i < 4; i++) begin
            wait(seed_ready) @ (posedge clk);
            seed_data = seeds[i];
            seed_valid = 1'b1;
        end

        @ (posedge clk);
        seed_valid = 1'b0;
        result_ready = 1'b0;

        wait (request_ready) @ (posedge clk);
        request_valid = 1'b1;
        @ (posedge clk);
        request_valid = 1'b0;
        wait (result_valid) @ (posedge clk);

        @ (posedge clk) $display("s0: %h, s1: %h, s2: %h, s3: %h", s0, s1, s2, s3);
        @ (posedge clk) $display("s0: %h, s1: %h, s2: %h, s3: %h", s0, s1, s2, s3);
        @ (posedge clk) $display("s0: %h, s1: %h, s2: %h, s3: %h", s0, s1, s2, s3);
        result_ready = 1'b1;

        $display("Result: %h", result_data);

        #20 // go in idle
        @ (posedge clk) rst_n = 1'b0;
        #14.5 rst_n = 1'b1;

        // Test 5: arithmetic overflow -> PASSED

        $display("-----TEST 5: ARITHMETIC OVERFLOW-----");
        $readmemh("tv/overflow.hex", seeds_overflow);

        for (int i = 0; i < 6; i++) begin
            // every i is a test
            for (int j = i*4; j < i*4 + 4; j++) begin
                wait(seed_ready) @ (posedge clk);
                seed_data = seeds_overflow[j];
                seed_valid = 1'b1;
            end

            @ (posedge clk);
            seed_valid = 1'b0;
            reseed = 1'b0;

            wait (request_ready) @ (posedge clk);
            request_valid = 1'b1;
            @ (posedge clk);
            request_valid = 1'b0;
            wait (result_valid) @ (posedge clk);
            result_ready = 1'b1;
            $display("Result %0d: %h", i, result_data);
            //$display("s0: %h, s1: %h, s2: %h, s3: %h", s0, s1, s2, s3);

            @ (posedge clk);
            request_valid = 1'b0;
            reseed = 1'b1;
        end

        reseed = 1'b0;

        rst_n = 1'b0;
        #14.5 rst_n = 1'b1;

        // Test 6: reset during every operating phase -> PASSED
        $display("-----TEST 6: RESET DURING EVERY OPERATING PHASE-----");

        // Reset inside LOAD_SEED (after 2 loaded seed)
        for(int i = 0; i < 4; i++) begin
            if (i == 2) begin
                #12 rst_n = 1'b0;
                #14.5 rst_n = 1'b1;
                break;
            end
            wait(seed_ready) @ (posedge clk);
            seed_data = seeds[i];
            seed_valid = 1'b1;
        end

        seed_valid = 1'b0;

        $display("Reset during LOAD_SEED");
        $display("s0: %h, s1: %h, s2: %h, s3: %h", s0, s1, s2, s3);


        // If it worked, now we are reseeding the internal seed states
        for(int i = 0; i < 4; i++) begin
            wait(seed_ready) @ (posedge clk);
            seed_data = seeds[i];
            seed_valid = 1'b1;
        end

        @ (posedge clk);
        seed_valid = 1'b0;

        // reset inside IDLE
        #11.5 rst_n = 1'b0;
        #14.5 rst_n = 1'b1;

        $display("Reset during IDLE");
        $display("s0: %h, s1: %h, s2: %h, s3: %h", s0, s1, s2, s3);

        @ (posedge clk);

        // If it worked, now we are reseeding the internal seed states
        for(int i = 0; i < 4; i++) begin
            wait(seed_ready) @ (posedge clk);
            seed_data = seeds[i];
            seed_valid = 1'b1;
        end

        @ (posedge clk);
        seed_valid = 1'b0;

        // Reset during STAGE_1
        wait (request_ready) @ (posedge clk);
        request_valid = 1'b1;
        #11.5 rst_n = 1'b0; 
        #14.5 rst_n = 1'b1;
        request_valid = 1'b0;

        $display("Reset during STAGE 1");
        $display("s0: %h, s1: %h, s2: %h, s3: %h", s0, s1, s2, s3);


        // If it worked, now we are reseeding the internal seed states
        for(int i = 0; i < 4; i++) begin
            wait(seed_ready) @ (posedge clk);
            seed_data = seeds[i];
            seed_valid = 1'b1;
        end

        @ (posedge clk);
        seed_valid = 1'b0;

        // reset during STAGE_2
        wait (request_ready) @ (posedge clk);
        request_valid = 1'b1;
        #21.5 rst_n = 1'b0;
        #14.5 rst_n = 1'b1;
        request_valid = 1'b0;

        $display("Reset during STAGE 2");
        $display("s0: %h, s1: %h, s2: %h, s3: %h", s0, s1, s2, s3);

        // If it worked, now we are reseeding the internal seed states
        for(int i = 0; i < 4; i++) begin
            wait(seed_ready) @ (posedge clk);
            seed_data = seeds[i];
            seed_valid = 1'b1;
        end

        @ (posedge clk);
        seed_valid = 1'b0;

        // reset during STAGE_3
        wait (request_ready) @ (posedge clk);
        request_valid = 1'b1;

        #31.5 rst_n = 1'b0;
        #14.5 rst_n = 1'b1;

        request_valid = 1'b0;
        result_ready = 1'b0;

        $display("Reset during STAGE 3");
        $display("s0: %h, s1: %h, s2: %h, s3: %h", s0, s1, s2, s3);

        // If it worked, now we are reseeding the internal seed states
        for(int i = 0; i < 4; i++) begin
            wait(seed_ready) @ (posedge clk);
            seed_data = seeds[i];
            seed_valid = 1'b1;
        end

        @ (posedge clk);
        seed_valid = 1'b0;

        // operating phases
        wait (request_ready) @ (posedge clk);
        request_valid = 1'b1;
        @ (posedge clk);
        request_valid = 1'b0;

        // reset during DONE
        wait (result_valid) @ (posedge clk);
        #2 rst_n = 1'b0;
        #14.5 rst_n = 1'b1;

        $display("Reset during DONE");
        $display("s0: %h, s1: %h, s2: %h, s3: %h", s0, s1, s2, s3);

        // Test 7: several consecutive requests -> PASSED
        $display("-----TEST 7: SEVERAL CONSECUTIVE REQUESTS-----");
        for (int i = 4; i < 8; i++) begin
            wait(seed_ready) @ (posedge clk);
            seed_data = seeds[i];
            seed_valid = 1'b1;
        end

        @ (posedge clk);
        seed_valid = 1'b0;
        reseed = 1'b0;

        for (int i = 0; i < 50; i++) begin
            wait (request_ready) @ (posedge clk);
            request_valid = 1'b1;
            @ (posedge clk);
            request_valid = 1'b0;
            wait (result_valid) @ (posedge clk);
            result_ready = 1'b1;
            $display("Result %0d: %h", i, result_data);
            //$display("s0: %h, s1: %h, s2: %h, s3: %h", s0, s1, s2, s3);
        end

        @ (posedge clk);
        request_valid = 1'b0;
        $stop;
        
    end

endmodule