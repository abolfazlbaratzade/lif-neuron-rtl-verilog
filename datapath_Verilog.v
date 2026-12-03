module LIF_datapath(
    input clk,
    input [11:0] d_Vth, 
    input [11:0] d_Vrest,
    input [7:0] d_input_spikes,
    input ld_Vn, 
    input ld_temp, 
    input ld_Vth, 
    input ld_spikes, 
    input ld_Vrest,
    input ld_spike_ff,
    input sel_Vn, 
    input sel_alu_a, 
    input [1:0] sel_alu_b,
    input [1:0] op_code, 
    input en_cnt, 
    input rst_cnt, 
    output cmp_ge,
    output spike_out,
    output cout,
    output signed [11:0] alu_out
);

// Internal Wires
wire signed [11:0] Vrest_out, Vth_out, TempReg_out, Vn_out;
wire signed [11:0] alu_a_mux_out, alu_b_mux_out, Vn_input_mux_out, ROM_out, ROM_mux_out;
wire [7:0] input_spikes_reg_out;
wire input_spike_mux_out;
wire [2:0] cnt;

// Registers
register_12bit Vth_reg (
    .clk(clk), 
    .ld(ld_Vth), 
    .d_in(d_Vth), 
    .d_out(Vth_out)
);

register_12bit Vrest_reg (
    .clk(clk), 
    .ld(ld_Vrest), 
    .d_in(d_Vrest), 
    .d_out(Vrest_out)
);

register_12bit Vn_reg (
    .clk(clk), 
    .ld(ld_Vn), 
    .d_in(Vn_input_mux_out), 
    .d_out(Vn_out)
);

register_12bit Temp_reg (
    .clk(clk), 
    .ld(ld_temp), 
    .d_in(alu_out), 
    .d_out(TempReg_out)
);

register_8bit input_spikes_reg (
    .clk(clk), 
    .ld(ld_spikes), 
    .d_in(d_input_spikes), 
    .d_out(input_spikes_reg_out)
);

// Flip Flops
d_ff spike_ff (
    .clk(clk),
    .ld(ld_spike_ff),
    .d(cmp_ge), 
    .q(spike_out)
);

// Multiplexers
mux2to1_12bit alu_input_a_mux (
    .i1(Vn_out), 
    .i0(Vrest_out), 
    .sel(sel_alu_a), 
    .out(alu_a_mux_out)
);

mux2to1_12bit Vn_input_mux (
    .i1(alu_out), 
    .i0(Vrest_out), 
    .sel(sel_Vn), 
    .out(Vn_input_mux_out)
);

mux2to1_12bit ROM_mux (
    .i1(ROM_out), 
    .i0(12'b0), 
    .sel(input_spike_mux_out), 
    .out(ROM_mux_out)
);

mux4to1_12bit alu_input_b_mux (
    .i3(ROM_mux_out), 
    .i2(Vth_out), 
    .i1(TempReg_out), 
    .i0(Vn_out), 
    .sel(sel_alu_b), 
    .out(alu_b_mux_out)
);

mux8to1_1bit input_spikes_mux (
    .i(input_spikes_reg_out), 
    .sel(cnt), 
    .out(input_spike_mux_out)
);

// ALU
ALU_12bit alu (
    .a(alu_a_mux_out), 
    .b(alu_b_mux_out), 
    .op_code(op_code), 
    .cmp_ge(cmp_ge), 
    .alu_out(alu_out)
);

// Counter
counter_3bit counter (
    .clk(clk), 
    .en_cnt(en_cnt), 
    .rst_cnt(rst_cnt), 
    .cnt(cnt), 
    .cout(cout)
);

// ROM
ROM_8x12 ROM_inst (
    .addr(cnt), 
    .data_out(ROM_out)
);

endmodule