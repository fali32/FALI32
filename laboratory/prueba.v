`timescale 1ns/1ps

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


module prueba;

    reg clk = 0;
    reg reset = 1;
    wire [31:0] cuenta;

    contador dut(clk, reset, cuenta);

    always #5 clk = ~clk;

    initial begin
        $dumpfile("prueba.vcd");
        $dumpvars(0, prueba);

        @(negedge clk);
        reset = 0;

        repeat (4) @(posedge clk);
        @(negedge clk);

        if (cuenta === 32'd4)
            $display("FALI32: PRUEBA CORRECTA");
        else
            $fatal(1, "ERROR EN EL CONTADOR");

        $finish;
    end

endmodule
