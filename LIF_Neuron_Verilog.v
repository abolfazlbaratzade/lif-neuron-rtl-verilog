
// Top-Level Module 
module LIF_Neuron(
    clk, rst, Vth_en, Vth, Vrest_en, Vrest, input_spikes, start,
    spike_out, valid
);

input clk, rst, Vth_en, Vrest_en, start;
input signed [11:0] Vth, Vrest;
input [7:0] input_spikes;
output spike_out, valid;

wire ld_Vn, ld_temp, ld_spikes, ld_spike_ff;
wire sel_Vn, sel_alu_a;
wire [1:0] sel_alu_b, op_code;
wire en_cnt, rst_cnt;
wire cmp_ge, cout;
wire signed [11:0] alu_out;

LIF_datapath dp (
    .clk(clk),
    .d_Vth(Vth),
    .d_Vrest(Vrest),
    .d_input_spikes(input_spikes),
    .ld_Vn(ld_Vn),
    .ld_temp(ld_temp),
    .ld_Vth(Vth_en),
    .ld_spikes(ld_spikes),
    .ld_Vrest(Vrest_en),
    .ld_spike_ff(ld_spike_ff),
    .sel_Vn(sel_Vn),
    .sel_alu_a(sel_alu_a),
    .sel_alu_b(sel_alu_b),
    .op_code(op_code),
    .en_cnt(en_cnt),
    .rst_cnt(rst_cnt),
    .cmp_ge(cmp_ge),
    .spike_out(spike_out),
    .cout(cout),
    .alu_out(alu_out)
);

LIF_controller cu (
    .clk(clk),
    .rst(rst),
    .start(start),
    .Vrest_en(Vrest_en),
    .cout(cout),
    .cmp_ge(cmp_ge),
    .ld_Vn(ld_Vn),
    .ld_temp(ld_temp),
    .ld_spikes(ld_spikes),
    .ld_spike_ff(ld_spike_ff),
    .sel_Vn(sel_Vn),
    .sel_alu_a(sel_alu_a),
    .sel_alu_b(sel_alu_b),
    .op_code(op_code),
    .en_cnt(en_cnt),
    .rst_cnt(rst_cnt),
    .valid(valid)
);

endmodule
