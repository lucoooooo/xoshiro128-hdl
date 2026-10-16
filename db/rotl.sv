module rotl (
    input [31:0] x,
    input [4:0] n,
    output [31:0] result,
);  
    assign result = (n == 5'd0) ? x : ((x << n) | (x >> (-n))) // 32-n mod 32 = -n mod 32
endmodule;