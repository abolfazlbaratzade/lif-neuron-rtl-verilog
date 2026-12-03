`define S0_IDLE     4'b0000
`define S1_INIT     4'b0001
`define S2_WAIT     4'b0010
`define S3_SH_V     4'b0011
`define S4_SUB_V    4'b0100
`define S5_ACC      4'b0101
`define S6_SH_VR    4'b0110
`define S7_ADD_VR   4'b0111
`define S8_CMP      4'b1000
`define S9_FIRE     4'b1001
`define S10_DONE    4'b1010

//*************************************************
module LIF_controller(
    clk, rst, start, Vrest_en, cout, cmp_ge,
    ld_Vn, ld_temp, ld_spikes, ld_spike_ff,
    sel_Vn, sel_alu_a, sel_alu_b, op_code,
    en_cnt, rst_cnt, valid
);

input clk, rst, start, Vrest_en, cout, cmp_ge;
output ld_Vn, ld_temp, ld_spikes, ld_spike_ff;
output sel_Vn, sel_alu_a;
output [1:0] sel_alu_b, op_code;
output en_cnt, rst_cnt, valid;

reg ld_Vn, ld_temp, ld_spikes, ld_spike_ff;
reg sel_Vn, sel_alu_a;
reg [1:0] sel_alu_b, op_code;
reg en_cnt, rst_cnt, valid;

reg [3:0] ps, ns;

// State Register
always @(posedge clk) begin
    if (rst)
        ps <= `S0_IDLE;
    else
        ps <= ns;
end

// Next State Logic
always @(ps or start or Vrest_en or cout or cmp_ge) begin
    case (ps)
        `S0_IDLE: begin
            if (Vrest_en)
                ns = `S1_INIT;
            else if (start)
                ns = `S2_WAIT;
            else
                ns = `S0_IDLE;
        end

	`S1_INIT: ns = `S0_IDLE;

        `S2_WAIT:   ns = start ? `S2_WAIT : `S3_SH_V;

        `S3_SH_V:   ns = `S4_SUB_V;

        `S4_SUB_V:  ns = `S5_ACC;

        `S5_ACC:    ns = cout ? `S6_SH_VR : `S5_ACC;

        `S6_SH_VR:  ns = `S7_ADD_VR;

        `S7_ADD_VR: ns = `S8_CMP;

        `S8_CMP:    ns = cmp_ge ? `S9_FIRE : `S10_DONE;

        `S9_FIRE:   ns = `S10_DONE;

        `S10_DONE: begin
            if (Vrest_en)
                ns = `S1_INIT;
            else if (start)
                ns = `S2_WAIT;
            else
                ns = `S10_DONE;
        end

        default:    ns = `S0_IDLE;
    endcase
end

// Output Logic (Moore)
always @(ps) begin
    {ld_Vn, ld_temp, ld_spikes, ld_spike_ff, sel_Vn, sel_alu_a, en_cnt, rst_cnt, valid} = 9'b0_0000_0000;
    sel_alu_b = 2'b00;
    op_code   = 2'b00;

    case (ps)
        `S0_IDLE: begin
            rst_cnt = 1'b1;
        end

        `S1_INIT: begin
            sel_Vn = 1'b0; // Vn <= Vrest
            ld_Vn  = 1'b1;
        end

        `S2_WAIT: begin
            ld_spikes = 1'b1;
        end

        `S3_SH_V: begin
            sel_alu_a = 1'b1;  // a = Vn
            op_code   = 2'b10; // a >>> 2
            ld_temp   = 1'b1;  // Temp <= Vn >>> 2
        end

        `S4_SUB_V: begin
            sel_alu_a = 1'b1;  // a = Vn
            sel_alu_b = 2'b01; // b = Temp
            op_code   = 2'b01; // a - b
            sel_Vn    = 1'b1;
            ld_Vn     = 1'b1;  // Vn <= Vn - (Vn >>> 2)
        end

        `S5_ACC: begin
            sel_alu_a = 1'b1;  // a = Vn
            sel_alu_b = 2'b11; // b = weight_mux
            op_code   = 2'b00; // a + b
            sel_Vn    = 1'b1;
            ld_Vn     = 1'b1;  // Vn <= Vn + weight
            en_cnt    = 1'b1;
        end

        `S6_SH_VR: begin
            sel_alu_a = 1'b0;  // a = Vrest
            op_code   = 2'b10; // a >>> 2
            ld_temp   = 1'b1;  // Temp <= Vrest >>> 2
        end

        `S7_ADD_VR: begin
            sel_alu_a = 1'b1;  // a = Vn
            sel_alu_b = 2'b01; // b = Temp
            op_code   = 2'b00; // a + b
            sel_Vn    = 1'b1;
            ld_Vn     = 1'b1;  // Vn <= Vn + (Vrest >>> 2)
        end

        `S8_CMP: begin
            sel_alu_a   = 1'b1;  // a = Vn
            sel_alu_b   = 2'b10; // b = Vth
            op_code     = 2'b11; // a >= b
            ld_spike_ff = 1'b1;  // spike_out <= cmp_ge
        end

        `S9_FIRE: begin
            sel_Vn = 1'b0; // Vn <= Vrest
            ld_Vn  = 1'b1;
        end

        `S10_DONE: begin
            valid   = 1'b1;
            rst_cnt = 1'b1;
        end

        default: begin
            {ld_Vn, ld_temp, ld_spikes, ld_spike_ff, sel_Vn, sel_alu_a, en_cnt, rst_cnt, valid} = 9'b0_0000_0000;
            sel_alu_b = 2'b00;
            op_code   = 2'b00;
        end
    endcase
end

endmodule
