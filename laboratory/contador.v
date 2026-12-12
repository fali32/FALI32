module contador(
    input wire clk,
    input wire reset,
    output reg [31:0] cuenta
);

    always @(posedge clk) begin
        if (reset)
            cuenta <= 32'd0;
        else
            cuenta <= cuenta + 32'd1;
    end

endmodule
