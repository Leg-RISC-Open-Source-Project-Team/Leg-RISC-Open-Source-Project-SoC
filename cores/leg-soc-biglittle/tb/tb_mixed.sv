`timescale 1ns/1ps
// SPDX-License-Identifier: Apache-2.0
module tb_mixed;
    localparam int N = `NB + `NL;
    logic clk=0, rst_n=0, passed, failed;
    always #5 clk = ~clk;
    leg_soc_biglittle_4c #(.NUM_BIG(`NB), .NUM_LITTLE(`NL), .USE_MAX9(1),
        .ROM_HEX("mixed.hex")) dut (
        .clk, .rst_n, .mon_addr(6'd0), .mon_rdata(),
        .cluster_pass(passed), .cluster_fail(failed));
    int age[0:N-1], updates[0:N-1], snoops[0:N-1];
    logic [67:0] held[0:N-1];
    initial begin
        #40 rst_n=1;
        for (int cycle=0; cycle<50000; cycle++) begin
            @(negedge clk);
            if (!$onehot0(dut.wr_grant)) $fatal(1,"multiple winners");
            for (int i=0; i<N; i++) begin
                if (age[i]!=0 && (!dut.dbus_req[i] || !dut.dbus_we[i] ||
                    held[i] !== {dut.dbus_paddr[i],dut.dbus_be[i],dut.dbus_wdata[i]}))
                    $fatal(1,"CPU%0d dropped a stalled write",i);
                held[i]={dut.dbus_paddr[i],dut.dbus_be[i],dut.dbus_wdata[i]};
                age[i]=dut.dbus_ready[i] ? 0 : age[i]+1;
                if (age[i]>=N) $fatal(1,"unfair grant");
                if (dut.snoop_val[i]) snoops[i]++;
                if (dut.coh_wr_grant[i] && dut.dbus_paddr[i]==32'h20000000)
                    begin
                        if (dut.dbus_wdata[i] !== dut.ram_b0[0]+32'd1)
                            $fatal(1,"CPU%0d stale increment %0d -> %0d",i,dut.ram_b0[0],dut.dbus_wdata[i]);
                        updates[i]++;
                    end
            end
            if (passed || failed || cycle==49999) begin
                $display("N=%0d cycles=%0d count=%0d turn=%0d sum=%0d commits=%0d collisions=%0d stalls=%0d broadcasts=%0d",
                    N,cycle,dut.ram_b0[0],dut.ram_b1[0],dut.ram_b2[0],dut.scu_excl_commits,
                    dut.scu_excl_collisions,dut.stalls,dut.scu_snoop_bcasts);
                for (int i=0; i<N; i++)
                    $display("CPU%0d pc=%h retired=%0d updates=%0d snoops=%0d",i,dut.ibus_paddr[i],dut.perf_inst[i],updates[i],snoops[i]);
                if (dut.stalls===0 || dut.scu_excl_collisions===0 ||
                    {dut.ram_b1[3],dut.ram_b0[3]} !== (64'h0101010101010101 >> (8*(8-N))) ||
                    dut.scu_snoop_bcasts !== N*(16+128+64+1))
                    $fatal(1,"missing contention, byte write or snoop");
                if (passed!==1 || failed!==0 || dut.ram_b0[0]!==64*N ||
                    dut.ram_b2[0]!==4*N*(N+1) || dut.scu_excl_commits!==64*N)
                    $fatal(1,"bad signature, memory, or exclusive count");
                for (int i=0; i<N; i++)
                    if (updates[i]!=64 || snoops[i]==0 || dut.perf_inst[i]===0)
                        $fatal(1,"CPU%0d missing coverage",i);
                $display("MIXED PASS %0d+%0d",`NB,`NL);
                $finish;
            end
        end
    end
endmodule
