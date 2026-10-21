module control_unit(

    input clk,
    input rst_n,
    input seed_valid,
    input request_valid,
    input reseed,
    input seed_zero,
    input result_ready,


    output busy,    
    output reg result_valid,
    output reg request_ready,
    output reg seed_ready,
    output reg en0,
    output reg en1,
    output reg en2,
    output reg en3,
    output reg c1,
    output reg c2,
    output reg commit_state_sel,
    output reg seed_error,
    output reg selector
    //output reg [2:0] current_state // Ci serve per il modelsim
);
    localparam LOAD_SEED = 3'b000;
    localparam IDLE = 3'b001;
    localparam STAGE_1 = 3'b010;
    localparam STAGE_2 = 3'b011;
    localparam STAGE_3 = 3'b100;
    localparam DONE = 3'b101;

    reg [2:0] counter_seed;
    reg [2:0] current_state;
    reg [2:0] next_state;

    assign busy = (current_state == STAGE_1) || (current_state == STAGE_2) || (current_state == STAGE_3) || (current_state == DONE);


    // state register
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            current_state <= LOAD_SEED;
            counter_seed  <= 3'd0;
            seed_error <= 1'b0;
        end else begin
            current_state <= next_state;
            if((current_state == LOAD_SEED && counter_seed == 3'd4))
                seed_error <= seed_zero;
            if ((current_state == LOAD_SEED && counter_seed == 3'd4 && seed_zero) || (current_state == IDLE && reseed))
                counter_seed <= 3'd0;
            else if (current_state == LOAD_SEED && counter_seed < 3'd4 && seed_valid)
                counter_seed <= counter_seed + 3'd1;
        end
    end 




    //next state & output logic
    always_comb 
    begin
        //default value
        next_state = current_state; 
        seed_ready = 1'b0;
        en0 = 1'b0;
        en1 = 1'b0;
        en2 = 1'b0;
        en3 = 1'b0;
        c1 = 1'b0;
        c2 = 1'b0;
        commit_state_sel = 1'b0;
        selector = 1'b0;
        request_ready = 1'b0;
        result_valid = 1'b0;
        case(current_state)
            LOAD_SEED: begin
                seed_ready = 1'b1;
                if(counter_seed == 3'd4)
                begin
                    seed_ready = 1'b0;
                    if(seed_zero)
                    begin
                        next_state = LOAD_SEED;
                    end else
                        begin
                            next_state = IDLE;
                        end
                        
                end else if (seed_valid)
                begin
                    next_state = LOAD_SEED;
                    case(counter_seed)
                        3'd0: en0 = 1'b1;
                        3'd1: en1 = 1'b1; 
                        3'd2: en2 = 1'b1;
                        3'd3: en3 = 1'b1;
                        default:;
                    endcase
                    
			    end
            end
            IDLE: begin
                if(reseed) begin
                    request_ready = 1'b0;
                    next_state = LOAD_SEED;
                end else begin
                    request_ready = 1'b1;
                    if(request_valid)
                        next_state = STAGE_1;
                end
            end
            STAGE_1: begin
                next_state = STAGE_2;
                selector = 1'b1;
                c1 = 1'b1; //da controllare
            end
            STAGE_2: begin
                next_state = STAGE_3;
                c2 = 1'b1;
            end
            STAGE_3: begin
                next_state = DONE;
                selector = 1'b0;
                commit_state_sel = 1'b1;
                en0 = 1'b1;
                en1 = 1'b1; 
                en2 = 1'b1;
                en3 = 1'b1;
            end
            DONE: begin
                result_valid = 1'b1;
                if(result_ready)
                begin
                    next_state = IDLE;
                end
            end
            default: next_state = LOAD_SEED;
        endcase
    end
    

endmodule

