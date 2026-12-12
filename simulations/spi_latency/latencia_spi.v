`timescale 1ns/1ps

// Modelo temporal de prueba, no controlador SPI/DMA sintetizable.
module latencia_spi;
    localparam BYTE_CYCLES = 80; // SPI 10 MHz, reloj interno 100 MHz
    localparam SPI_END = 7 * BYTE_CYCLES;
    localparam MANAGER = 2; // ciclos supuestos, con un nucleo libre
    localparam SAMPLE = 48'h1234_ABCD_5678;

    reg clk = 0;
    always #5 clk = ~clk;

    integer ciclo = 0;
    integer i;
    reg [47:0] rx = 0;
    reg [7:0] dato;
    reg [31:0] ram_s0 = 0, ram_s1 = 0;
    reg [31:0] ram_b0 = 0, ram_b1 = 0;
    reg [31:0] lectura_d0 = 0, lectura_d1 = 0;
    reg [31:0] lectura_s0 = 0, lectura_s1 = 0;
    reg [31:0] lectura_b0 = 0, lectura_b1 = 0;
    reg listo_directo = 0, listo_stream = 0, listo_buffer = 0;
    reg calcula_directo = 0, calcula_stream = 0, calcula_buffer = 0;
    integer t_directo = 0, t_stream = 0, t_buffer = 0;
    integer fin_directo = 0, fin_stream = 0, fin_buffer = 0;

    initial begin
        $dumpfile("latencia_spi.vcd");
        $dumpvars(0, latencia_spi);
        // Primer flanco: origen de tiempos (ciclo 0).
        @(posedge clk);
        repeat (SPI_END + MANAGER + 4) begin
            @(posedge clk);
            ciclo = ciclo + 1;

            // Primer byte: comando. Luego llegan seis bytes de muestra.
            // No se simulan las transiciones de SCLK ni de MOSI/MISO.
            if (ciclo % BYTE_CYCLES == 0 && ciclo > BYTE_CYCLES && ciclo <= SPI_END) begin
                i = ciclo / BYTE_CYCLES - 1;
                dato = SAMPLE >> ((6-i)*8);
                rx = {rx[39:0], dato};
            end

            // A: registros del SPI; publicacion al recibir la muestra completa.
            if (ciclo == SPI_END) begin
                listo_directo = 1;
                t_directo = ciclo;
            end

            // B: DMA en streaming. Una palabra de 32 bits por ciclo supuesto.
            // Escribe los primeros cuatro bytes mientras SPI sigue recibiendo.
            if (ciclo == 5*BYTE_CYCLES + 1) ram_s0 = rx[31:0];
            if (ciclo == SPI_END + 1) begin
                ram_s1 = {16'b0, rx[15:0]};
                listo_stream = 1;
                t_stream = ciclo;
            end

            // C: DMA que espera a que termine SPI y luego copia dos palabras.
            if (ciclo == SPI_END + 1) ram_b0 = rx[47:16];
            if (ciclo == SPI_END + 2) begin
                ram_b1 = {16'b0, rx[15:0]};
                listo_buffer = 1;
                t_buffer = ciclo;
            end

            // Mismo Manager y dos lecturas de un ciclo en las tres variantes.
            // Cada variante representa un sistema independiente, sin contencion.
            if (listo_directo && ciclo == t_directo + MANAGER + 1)
                lectura_d0 = rx[47:16];
            if (listo_directo && ciclo == t_directo + MANAGER + 2) begin
                lectura_d1 = {16'b0, rx[15:0]};
                calcula_directo = 1;
                fin_directo = ciclo;
            end
            if (listo_stream && ciclo == t_stream + MANAGER + 1)
                lectura_s0 = ram_s0;
            if (listo_stream && ciclo == t_stream + MANAGER + 2) begin
                lectura_s1 = ram_s1;
                calcula_stream = 1;
                fin_stream = ciclo;
            end
            if (listo_buffer && ciclo == t_buffer + MANAGER + 1)
                lectura_b0 = ram_b0;
            if (listo_buffer && ciclo == t_buffer + MANAGER + 2) begin
                lectura_b1 = ram_b1;
                calcula_buffer = 1;
                fin_buffer = ciclo;
            end
        end

        if ({lectura_d0, lectura_d1[15:0]} !== SAMPLE ||
            {lectura_s0, lectura_s1[15:0]} !== SAMPLE ||
            {lectura_b0, lectura_b1[15:0]} !== SAMPLE ||
            !calcula_directo || !calcula_stream || !calcula_buffer)
            $fatal(1, "ERROR: muestra incorrecta o incompleta");

        $display("SPI: %0d ciclos", SPI_END);
        $display("Directo:          %0d ciclos (%0d ns)", fin_directo, fin_directo*10);
        $display("DMA streaming:    %0d ciclos (%0d ns)", fin_stream, fin_stream*10);
        $display("DMA tras lectura: %0d ciclos (%0d ns)", fin_buffer, fin_buffer*10);
        $display("FALI32: DATOS CORRECTOS EN LAS TRES VARIANTES");
        $finish;
    end
endmodule
