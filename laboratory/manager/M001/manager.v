// FALI32 - Manager M001, prototipo RTL de planificacion.
// Prioridades 0..3. Entre iguales: llegada mas antigua; simultaneas:
// menor duracion estimada; empate total: menor ID.
// Eventos de una misma tarea se agrupan en un bit pendiente.
module manager (
    input wire clk, reset, run,
    input wire cfg_we,
    input wire [4:0] cfg_id,
    input wire [1:0] cfg_priority,
    input wire [15:0] cfg_duration,
    input wire [31:0] events,
    input wire [1:0] core_done, core_paused,
    output reg [1:0] dispatch, resume,
    output reg [4:0] task0, task1,
    output reg [1:0] busy, preempt,
    output wire [31:0] ready_mask
);
    reg [31:0] configured, pending, suspended;
    reg [1:0] priority_mem [0:31];
    reg [15:0] duration_mem [0:31];
    reg [31:0] arrival [0:31];
    reg [31:0] tick;
    wire [31:0] running = (busy[0] ? (32'b1 << task0) : 32'b0) |
                          (busy[1] ? (32'b1 << task1) : 32'b0);
    assign ready_mask = configured & (pending | suspended) & ~running;

    // Registro de candidato: valido, prioridad, llegada, duracion, ID.
    // Comparacion temporal modular: diferencia menor a 2^31 ciclos.
    function [55:0] best;
        input [55:0] a, b;
        begin
            if (!a[55]) best = b;
            else if (!b[55]) best = a;
            else if (a[54:53] != b[54:53])
                best = a[54:53] > b[54:53] ? a : b;
            else if (a[52:21] != b[52:21])
                best = $signed(a[52:21] - b[52:21]) < 0 ? a : b;
            else if (a[20:5] != b[20:5])
                best = a[20:5] < b[20:5] ? a : b;
            else best = a[4:0] < b[4:0] ? a : b;
        end
    endfunction

    // Arbol de torneo: cada rama devuelve los dos mejores candidatos.
    wire [55:0] first [1:63];
    wire [55:0] second [1:63];
    genvar g;
    generate
        for (g=0; g<32; g=g+1) begin: leaves
            localparam [4:0] ID = g;
            assign first[32+g] = {ready_mask[g], priority_mem[g],
                                  arrival[g], duration_mem[g], ID};
            assign second[32+g] = 56'b0;
        end
        for (g=1; g<32; g=g+1) begin: nodes
            wire [55:0] winner, alternate_l, alternate_r;
            assign winner = best(first[2*g], first[2*g+1]);
            assign alternate_l = best(second[2*g], first[2*g+1]);
            assign alternate_r = best(first[2*g], second[2*g+1]);
            assign first[g] = winner;
            assign second[g] = (winner[4:0] == first[2*g][4:0] &&
                                 first[2*g][55]) ? alternate_l : alternate_r;
        end
    endgenerate

    // Despacho doble. Preempcion estricta por prioridad, nunca por empate.
    // Al estar ambos ocupados se elige primero el de menor prioridad.
    // Mientras hay una suspension pendiente no se piden nuevas suspensiones;
    // se permite despachar al otro nucleo si queda libre.
    reg [1:0] launch, request;
    reg [4:0] launch_id0, launch_id1;
    reg [55:0] remaining, other;
    always @* begin
        launch=0; request=0; launch_id0=0; launch_id1=0;
        remaining=first[1]; other=second[1];
        if (run) begin
            if (!busy[0] && remaining[55]) begin
                launch[0]=1; launch_id0=remaining[4:0];
                remaining=other; other=0;
            end
            if (!busy[1] && remaining[55]) begin
                launch[1]=1; launch_id1=remaining[4:0];
                remaining=other; other=0;
            end
            if (preempt==0 && remaining[55]) begin
                if (busy[0] && !core_done[0] &&
                    (!busy[1] || core_done[1] ||
                     priority_mem[task0] <= priority_mem[task1])) begin
                    if (remaining[54:53] > priority_mem[task0]) begin
                        request[0]=1;
                        remaining=other; other=0;
                    end
                    if (busy[1] && !core_done[1] && remaining[55] &&
                        remaining[54:53] > priority_mem[task1]) request[1]=1;
                end else begin
                    if (busy[1] && !core_done[1] &&
                        remaining[54:53] > priority_mem[task1]) begin
                        request[1]=1;
                        remaining=other; other=0;
                    end
                    if (busy[0] && !core_done[0] && remaining[55] &&
                        remaining[54:53] > priority_mem[task0]) request[0]=1;
                end
            end
        end
    end

    integer i;
    always @(posedge clk) begin
        if (reset) begin
            configured<=0; pending<=0; suspended<=0; tick<=0;
            dispatch<=0; resume<=0; busy<=0; preempt<=0; task0<=0; task1<=0;
            for (i=0; i<32; i=i+1) begin
                priority_mem[i]<=0; duration_mem[i]<=0; arrival[i]<=0;
            end
        end else begin
            tick<=tick+1; dispatch<=0; resume<=0;
            // Configuracion solo en reposo. No se cambia la tabla en marcha.
            if (!run && cfg_we && busy==0 && pending==0 && suspended==0) begin
                configured[cfg_id]<=1;
                priority_mem[cfg_id]<=cfg_priority;
                duration_mem[cfg_id]<=cfg_duration;
            end
            if (run) begin
                for (i=0; i<32; i=i+1) begin
                    if (events[i] && configured[i] && !pending[i]) begin
                        pending[i]<=1;
                        if (!suspended[i]) arrival[i]<=tick;
                    end
                end
            end
            if (busy[0] && core_done[0]) begin
                busy[0]<=0; preempt[0]<=0;
            end else if (busy[0] && preempt[0] && core_paused[0]) begin
                busy[0]<=0; preempt[0]<=0; suspended[task0]<=1; arrival[task0]<=tick;
            end else if (request[0]) preempt[0]<=1;
            if (busy[1] && core_done[1]) begin
                busy[1]<=0; preempt[1]<=0;
            end else if (busy[1] && preempt[1] && core_paused[1]) begin
                busy[1]<=0; preempt[1]<=0; suspended[task1]<=1; arrival[task1]<=tick;
            end else if (request[1]) preempt[1]<=1;
            if (launch[0]) begin
                dispatch[0]<=1; busy[0]<=1; task0<=launch_id0;
                resume[0]<=suspended[launch_id0];
                if (suspended[launch_id0]) suspended[launch_id0]<=0;
                else pending[launch_id0]<=0;
            end
            if (launch[1]) begin
                dispatch[1]<=1; busy[1]<=1; task1<=launch_id1;
                resume[1]<=suspended[launch_id1];
                if (suspended[launch_id1]) suspended[launch_id1]<=0;
                else pending[launch_id1]<=0;
            end
        end
    end
endmodule
