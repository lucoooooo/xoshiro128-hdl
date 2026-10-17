module control_unit_tb;

    reg clk = 1'b0;
    reg rst_n;
    reg seed_valid;
    reg request_valid;
    reg reseed;
    reg seed_zero = 1'b0;
    reg result_valid;
    wire request_ready;
    wire seed_ready;
    wire result_ready;
    wire busy;
    wire en0;
    wire en1;
    wire en2;
    wire en3;
    wire c1;
    wire c2;
    wire commit_state;
    wire seed_error;
    wire selector;
    wire [2:0] current_state;

    
    always #5 clk = !clk;

    control_unit DUT (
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
        .commit_state (commit_state),
        .seed_error (seed_error),
        .selector (selector),
        .current_state (current_state)
    );

// 2. GESTIONE DEL RESET E DELLA STIMOLAZIONE
    initial begin
        // Inizializzazione ingressi
        rst_n = 1'b0;
        seed_valid = 1'b0;
        
        // Aspetta qualche colpo di clock con reset attivo
        #20;
        rst_n = 1'b1; // Rilascia il reset
        @(posedge clk);

        $display("Inizio caricamento seed...");
        
        // Ripeti per caricare i 4 pezzi di seed + 1 controllo
        repeat (4) begin
            @(posedge clk);
            seed_valid = 1'b1;
            // Aspettiamo che la FSM segnali seed_ready o diamo tempo al clock
            wait(seed_ready)@(posedge clk);
            seed_valid = 1'b0;
            #10; // piccolo spazio tra un invio e l'altro
        end

        #20;
        $display("Stato corrente finale: %b", current_state);
        $stop;
    end

endmodule;