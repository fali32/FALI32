`timescale 1ns/1ps
// Modelo temporal de laboratorio: NO RTL sintetizable ni controlador real.
module latencia_spi_carga;
    localparam SPI_END=560, MANAGER=2, CONTEXT=32, PERIOD=12500;
    localparam [47:0] SAMPLE=48'h1234_abcd_5678;
    integer caso, metodo, ciclo;
    integer ocupado, preemption, contencion;
    integer listo, asignado, inicio_preemp, espera_bram, lecturas;
    integer primera, terminado;
    reg bloqueado, escrito0, escrito1;
    reg [47:0] rx;
    reg [31:0] ram0, ram1, dato0, dato1;
    reg [7:0] dato;

    task ensayo;
        input integer m, busy, preempt, contention;
        integer c;
        begin
            metodo=m; ocupado=busy; preemption=preempt; contencion=contention;
            ciclo=0; listo=-1; asignado=-1; inicio_preemp=-1;
            espera_bram=0; lecturas=0; terminado=0;
            rx=0; ram0=0; ram1=0; dato0=0; dato1=0; dato=0;
            escrito0=0; escrito1=0; bloqueado=0;
            primera=(m==1) ? 401 : 561;
            #10;
            for(c=1; c<=PERIOD && terminado==0; c=c+1) begin
                #10;
                ciclo=c;
                // Trafico artificial que ocupa el puerto BRAM compartido.
                bloqueado=contention && ((c>=401 && c<=408) ||
                         (c>=561 && c<=576) || (c>=609 && c<=616));
                if(c>=160 && c<=SPI_END && c%80==0) begin
                    dato=SAMPLE >> ((7-c/80)*8);
                    rx={rx[39:0],dato};
                end
                if(m==0 && c==SPI_END) listo=c;
                if(m!=0) begin
                    if(!escrito0 && c>=primera) begin
                        if(bloqueado) espera_bram=espera_bram+1;
                        else begin
                            // A partir del ciclo 400 hay cuatro bytes;
                            // tras el 560 los seis bytes estan completos.
                            ram0=(m==1 && c<SPI_END) ? rx[31:0] : rx[47:16];
                            escrito0=1;
                        end
                    end else if(escrito0 && !escrito1 && c>SPI_END) begin
                        if(bloqueado) espera_bram=espera_bram+1;
                        else begin
                            ram1={16'b0,rx[15:0]}; escrito1=1; listo=c;
                        end
                    end
                end
                // Si ambos cores estan ocupados, C1 (menor prioridad)
                // termina naturalmente en 800; C2 lo hace en 900.
                // Preempcion: coste agregado supuesto de 32 ciclos.
                if(listo>=0 && asignado<0 && inicio_preemp<0 && c>=listo+MANAGER) begin
                    if(!busy || c>=800) asignado=c;
                    else if(preempt) inicio_preemp=c;
                end
                if(inicio_preemp>=0 && asignado<0 && c==inicio_preemp+CONTEXT)
                    asignado=c;
                // Dos lecturas de 32 bits, un ciclo por acceso concedido.
                if(asignado>=0 && c>asignado) begin
                    if(m!=0 && bloqueado) espera_bram=espera_bram+1;
                    else begin
                        if(lecturas==0) dato0=(m==0) ? rx[47:16] : ram0;
                        else dato1=(m==0) ? {16'b0,rx[15:0]} : ram1;
                        lecturas=lecturas+1;
                        if(lecturas==2) terminado=c;
                    end
                end
            end
            if(terminado==0 || {dato0,dato1[15:0]} !== SAMPLE)
                $fatal(1,"ERROR: caso %0d metodo %0d",caso,m);
            if(caso==1 && terminado!=564+m)
                $fatal(1,"ERROR: no reproduce la prueba original");
            if(caso==2 && terminado!=802) $fatal(1,"ERROR caso 2");
            if(caso==3 && terminado!=596+m) $fatal(1,"ERROR caso 3");
            if(caso==4 && terminado!=((m==0)?596:618)) $fatal(1,"ERROR caso 4");
            case(m)
                0: $write("Directo       ");
                1: $write("DMA streaming ");
                2: $write("DMA posterior ");
            endcase
            $display(" total=%0d listo=%0d asignado=%0d espera_bram=%0d preempt=%0d",terminado,listo,asignado,espera_bram,(inicio_preemp>=0));
        end
    endtask

    integer m;
    initial begin
        $dumpfile("latencia_spi_carga.vcd");
        $dumpvars(0,latencia_spi_carga);
        for(caso=1;caso<=4;caso=caso+1) begin
            $display("Caso %0d: ocupado=%0d preempcion=%0d contencion=%0d",caso,(caso>=2),(caso>=3),(caso==4));
            for(m=0;m<3;m=m+1) ensayo(m,(caso>=2),(caso>=3),(caso==4));
        end
        $display("FALI32: DATOS CORRECTOS EN LOS 12 ENSAYOS");
        $finish;
    end
endmodule
