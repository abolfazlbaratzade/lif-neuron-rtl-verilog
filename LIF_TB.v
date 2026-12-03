`timescale 1ns / 1ps

module LIF_Neuron_tb;

reg clk, rst, Vth_en, Vrest_en, start;
reg signed [11:0] Vth, Vrest;
reg [7:0] input_spikes;

wire spike_out, valid;
reg signed [11:0] vn_val;
real vn_real;

LIF_Neuron DUT (
    .clk(clk),
    .rst(rst),
    .Vth_en(Vth_en),
    .Vth(Vth),
    .Vrest_en(Vrest_en),
    .Vrest(Vrest),
    .input_spikes(input_spikes),
    .start(start),
    .spike_out(spike_out),
    .valid(valid)
);

always begin
    #10 clk = ~clk;
end

initial begin
    clk          = 1'b0;
    rst          = 1'b1;
    start        = 1'b0;
    Vth_en       = 1'b0;
    Vrest_en     = 1'b0;
    Vth          = 12'b0000_0000_0000;
    Vrest        = 12'b0000_0000_0000;
    input_spikes = 8'b0000_0000;

    #25 rst = 1'b0;

    #20;
    Vth      = 12'b0001_0000_0000;
    Vth_en   = 1'b1;
    Vrest    = 12'b1111_1110_0110;
    Vrest_en = 1'b1;

    #20;
    Vth_en   = 1'b0;
    Vrest_en = 1'b0;

    #40;

   // Test 1 | spike_out = 0, Vn = 000010010010 (+0.5703 V)
    input_spikes = 8'b1111_1011; start = 1'b1; #20 start = 1'b0; #300;
    vn_val = DUT.dp.Vn_out; vn_real = vn_val / 256.0;
    $display("Test  1 | Spikes=%b | spike_out=%b | Vn=%b (%0.4f V)", input_spikes, spike_out, vn_val, vn_real);

    // Test 2 | spike_out = 0, Vn = 000010100011 (+0.6367 V)
    input_spikes = 8'b0001_1010; start = 1'b1; #20 start = 1'b0; #300;
    vn_val = DUT.dp.Vn_out; vn_real = vn_val / 256.0;
    $display("Test  2 | Spikes=%b | spike_out=%b | Vn=%b (%0.4f V)", input_spikes, spike_out, vn_val, vn_real);

    // Test 3 | spike_out = 0, Vn = 000010001011 (+0.5430 V)
    input_spikes = 8'b0001_0001; start = 1'b1; #20 start = 1'b0; #300;
    vn_val = DUT.dp.Vn_out; vn_real = vn_val / 256.0;
    $display("Test  3 | Spikes=%b | spike_out=%b | Vn=%b (%0.4f V)", input_spikes, spike_out, vn_val, vn_real);

    // Test 4 | spike_out = 0, Vn = 000010000001 (+0.5039 V)
    input_spikes = 8'b0000_0010; start = 1'b1; #20 start = 1'b0; #300;
    vn_val = DUT.dp.Vn_out; vn_real = vn_val / 256.0;
    $display("Test  4 | Spikes=%b | spike_out=%b | Vn=%b (%0.4f V)", input_spikes, spike_out, vn_val, vn_real);

    // Test 5 | spike_out = 0, Vn = 000010111001 (+0.7227 V)
    input_spikes = 8'b0101_0111; start = 1'b1; #20 start = 1'b0; #300;
    vn_val = DUT.dp.Vn_out; vn_real = vn_val / 256.0;
    $display("Test  5 | Spikes=%b | spike_out=%b | Vn=%b (%0.4f V)", input_spikes, spike_out, vn_val, vn_real);

    // Test 6 | spike_out = 0, Vn = 000011011010 (+0.8516 V)
    input_spikes = 8'b0011_1101; start = 1'b1; #20 start = 1'b0; #300;
    vn_val = DUT.dp.Vn_out; vn_real = vn_val / 256.0;
    $display("Test  6 | Spikes=%b | spike_out=%b | Vn=%b (%0.4f V)", input_spikes, spike_out, vn_val, vn_real);

    // Test 7 | spike_out = 0, Vn = 000011011101 (+0.8633 V)
    input_spikes = 8'b1001_1100; start = 1'b1; #20 start = 1'b0; #300;
    vn_val = DUT.dp.Vn_out; vn_real = vn_val / 256.0;
    $display("Test  7 | Spikes=%b | spike_out=%b | Vn=%b (%0.4f V)", input_spikes, spike_out, vn_val, vn_real);

    // Test 8 | spike_out = 1, Vn = 111111100110 (-0.1016 V)
    input_spikes = 8'b0101_1110; start = 1'b1; #20 start = 1'b0; #300;
    vn_val = DUT.dp.Vn_out; vn_real = vn_val / 256.0;
    $display("Test  8 | Spikes=%b | spike_out=%b | Vn=%b (%0.4f V)", input_spikes, spike_out, vn_val, vn_real);

    // Test 9 | spike_out = 0, Vn = 000001000101 (+0.2695 V)
    input_spikes = 8'b0111_0000; start = 1'b1; #20 start = 1'b0; #300;
    vn_val = DUT.dp.Vn_out; vn_real = vn_val / 256.0;
    $display("Test  9 | Spikes=%b | spike_out=%b | Vn=%b (%0.4f V)", input_spikes, spike_out, vn_val, vn_real);

    // Test 10 | spike_out = 0, Vn = 000010100000 (+0.6250 V)
    input_spikes = 8'b1010_1010; start = 1'b1; #20 start = 1'b0; #300;
    vn_val = DUT.dp.Vn_out; vn_real = vn_val / 256.0;
    $display("Test 10 | Spikes=%b | spike_out=%b | Vn=%b (%0.4f V)", input_spikes, spike_out, vn_val, vn_real);

    // Test 11 | spike_out = 0, Vn = 000011101011 (+0.9180 V)
    input_spikes = 8'b1010_1110; start = 1'b1; #20 start = 1'b0; #300;
    vn_val = DUT.dp.Vn_out; vn_real = vn_val / 256.0;
    $display("Test 11 | Spikes=%b | spike_out=%b | Vn=%b (%0.4f V)", input_spikes, spike_out, vn_val, vn_real);

    // Test 12 | spike_out = 0, Vn = 000010110111 (+0.7148 V)
    input_spikes = 8'b0000_0101; start = 1'b1; #20 start = 1'b0; #300;
    vn_val = DUT.dp.Vn_out; vn_real = vn_val / 256.0;
    $display("Test 12 | Spikes=%b | spike_out=%b | Vn=%b (%0.4f V)", input_spikes, spike_out, vn_val, vn_real);

    // Test 13 | spike_out = 1, Vn = 111111100110 (-0.1016 V)
    input_spikes = 8'b1111_0111; start = 1'b1; #20 start = 1'b0; #300;
    vn_val = DUT.dp.Vn_out; vn_real = vn_val / 256.0;
    $display("Test 13 | Spikes=%b | spike_out=%b | Vn=%b (%0.4f V)", input_spikes, spike_out, vn_val, vn_real);

    // Test 14 | spike_out = 0, Vn = 000001011010 (+0.3516 V)
    input_spikes = 8'b1010_0111; start = 1'b1; #20 start = 1'b0; #300;
    vn_val = DUT.dp.Vn_out; vn_real = vn_val / 256.0;
    $display("Test 14 | Spikes=%b | spike_out=%b | Vn=%b (%0.4f V)", input_spikes, spike_out, vn_val, vn_real);

    // Test 15 | spike_out = 0, Vn = 000010111000 (+0.7188 V)
    input_spikes = 8'b1111_0000; start = 1'b1; #20 start = 1'b0; #300;
    vn_val = DUT.dp.Vn_out; vn_real = vn_val / 256.0;
    $display("Test 15 | Spikes=%b | spike_out=%b | Vn=%b (%0.4f V)", input_spikes, spike_out, vn_val, vn_real);

    // Test 16 | spike_out = 0, Vn = 000011101010 (+0.9141 V)
    input_spikes = 8'b1010_0010; start = 1'b1; #20 start = 1'b0; #300;
    vn_val = DUT.dp.Vn_out; vn_real = vn_val / 256.0;
    $display("Test 16 | Spikes=%b | spike_out=%b | Vn=%b (%0.4f V)", input_spikes, spike_out, vn_val, vn_real);

    // Test 17 | spike_out = 1, Vn = 111111100110 (-0.1016 V)
    input_spikes = 8'b1010_1010; start = 1'b1; #20 start = 1'b0; #300;
    vn_val = DUT.dp.Vn_out; vn_real = vn_val / 256.0;
    $display("Test 17 | Spikes=%b | spike_out=%b | Vn=%b (%0.4f V)", input_spikes, spike_out, vn_val, vn_real);

    // Test 18 | spike_out = 0, Vn = 000001100101 (+0.3945 V)
    input_spikes = 8'b1011_0110; start = 1'b1; #20 start = 1'b0; #300;
    vn_val = DUT.dp.Vn_out; vn_real = vn_val / 256.0;
    $display("Test 18 | Spikes=%b | spike_out=%b | Vn=%b (%0.4f V)", input_spikes, spike_out, vn_val, vn_real);

    // Test 19 | spike_out = 0, Vn = 000001010110 (+0.3359 V)
    input_spikes = 8'b0001_0000; start = 1'b1; #20 start = 1'b0; #300;
    vn_val = DUT.dp.Vn_out; vn_real = vn_val / 256.0;
    $display("Test 19 | Spikes=%b | spike_out=%b | Vn=%b (%0.4f V)", input_spikes, spike_out, vn_val, vn_real);

    // Test 20 | spike_out = 0, Vn = 000001001101 (+0.3008 V)
    input_spikes = 8'b0000_1100; start = 1'b1; #20 start = 1'b0; #300;
    vn_val = DUT.dp.Vn_out; vn_real = vn_val / 256.0;
    $display("Test 20 | Spikes=%b | spike_out=%b | Vn=%b (%0.4f V)", input_spikes, spike_out, vn_val, vn_real);
    
    #50 $stop;
end

endmodule
