module register(
    input clk,
    input rst_n,
    input we,
    input reg [31:0] data,
    output reg [31:0] out
);
    always_ff @ (posedge clk or negedge rst_n)
    begin
        if(!rst_n)
            out <= 32'd0;
        else if (we)
            out <= data;
    end

endmodule