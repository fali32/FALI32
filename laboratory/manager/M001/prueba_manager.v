`timescale 1ns/1ps
module prueba_manager;
    reg clk=0; always #5 clk=~clk;
    reg reset=1, run=0, cfg_we=0;
    reg [4:0] cfg_id=0;
    reg [1:0] cfg_priority=0, core_done=0, core_paused=0;
    reg [15:0] cfg_duration=0;
    reg [31:0] events=0;
    wire [1:0] dispatch,resume,busy,preempt;
    wire [4:0] task0,task1;
    wire [31:0] ready_mask;
    manager dut(.*);
    task step; begin @(posedge clk); #1; end endtask
    task cfg(input [4:0] id, input [1:0] pr, input [15:0] dur);
        begin cfg_we=1; cfg_id=id; cfg_priority=pr; cfg_duration=dur; step; cfg_we=0; end
    endtask
    task check(input condition, input [255:0] label_text);
        begin if (condition !== 1'b1) $fatal(1,"FALLO: %0s",label_text);
              else $display("OK: %0s",label_text); end
    endtask
    task event_mask(input [31:0] mask);
        begin events=mask; step; events=0; end
    endtask
    initial begin
        $dumpfile("manager.vcd"); $dumpvars(0,prueba_manager);
        step; reset=0;
        cfg(0,1,100); cfg(1,1,20); cfg(2,1,50);
        cfg(3,3,60); cfg(4,3,10); cfg(5,1,5);
        run=1;
        event_mask(32'h7); step;
        check(dispatch==2'b11 && task0==1 && task1==2,"doble despacho, menor duracion");
        event_mask(32'h18); step;
        check(preempt==2'b11,"doble solicitud de preempcion");
        core_paused=3; step; core_paused=0; step;
        check(dispatch==3 && task0==4 && task1==3 && resume==0,"dos tareas criticas");
        core_done=3; step; core_done=0; step;
        check(dispatch==3 && task0==0 && task1==1 && resume==2'b10,"FIFO y restauracion");
        core_done=3; step; core_done=0; step;
        check(dispatch==1 && task0==2 && resume==1,"restauracion segunda tarea");
        // Llegadas distintas con igual prioridad: la mas antigua gana,
        // incluso si su duracion es mayor. Un nucleo permanece ocupado.
        event_mask(32'h1); step;
        check(dispatch==2 && task1==0,"ocupar segundo nucleo");
        event_mask(32'h2); event_mask(32'h20); step;
        check(preempt==0,"sin preempcion por igual prioridad");
        core_done=1; step; core_done=0; step;
        check(dispatch==1 && task0==1,"llegada anterior antes de menor duracion");
        core_done=3; step; core_done=0; step;
        check(dispatch==1 && task0==5,"ejecutar tarea restante");
        $display("FALI32: PRUEBA MANAGER M001 CORRECTA"); $finish;
    end
endmodule
