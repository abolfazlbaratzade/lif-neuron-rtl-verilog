module mux2to1_12bit(i1, i0, sel, out);

input [11:0] i0, i1;
input sel;
output [11:0]out;

assign out = sel?i1:i0;

endmodule
//*****************************************************
module mux4to1_12bit(i3, i2, i1, i0, sel, out);

input [11:0] i0, i1, i2, i3;
input [1:0] sel;
output reg [11:0]out;

always @(i3 or i2 or i1 or i0 or sel) begin

case(sel)
2'b00: out = i0;
2'b01: out = i1;
2'b10: out = i2;
2'b11: out = i3;
default: out = 12'bx;
endcase

end 

endmodule
// *************************************************
module mux8to1_1bit(i, sel, out);

input [7:0] i;
input [2:0]sel;
output reg out;

always@(i or sel) begin

case(sel)
3'b000:out = i[0];
3'b001:out = i[1];
3'b010:out = i[2];
3'b011:out = i[3];
3'b100:out = i[4];
3'b101:out = i[5];
3'b110:out = i[6];
3'b111:out = i[7];
default: out = 1'bx;

endcase

end

endmodule
//******************************************************
module d_ff(clk,ld,d,q);

input clk, d, ld;
output reg q;

always @(posedge clk) 
	if(ld)
	q<=d;

endmodule
//**************************************************
 module register_12bit(clk,ld,d_in,d_out);

input clk,ld;
input signed [11:0] d_in;
output reg signed [11:0] d_out;

always@(posedge clk) begin

if(ld) d_out<=d_in;

end

endmodule
//*************************************************
module register_8bit(clk,ld,d_in,d_out);

input clk,ld;
input  [7:0] d_in;
output reg [7:0] d_out;

always@(posedge clk) begin

if(ld) d_out<=d_in;

end

endmodule
//*************************************************
module ALU_12bit(a,b,op_code,cmp_ge,alu_out);
input signed [11:0] a, b;
input [1:0] op_code;
output cmp_ge;
output reg signed [11:0]alu_out;

always @(a or b or op_code) begin 

case(op_code)
2'b00:alu_out = a+b;
2'b01:alu_out = a-b;
2'b10:alu_out = a>>>2;
2'b11: alu_out = (a >= b) ? 12'sd1 : 12'sd0;
default: alu_out = 12'bx;
endcase

end

assign cmp_ge = (a >= b);
endmodule
//***********************************************
module counter_3bit(clk, en_cnt, rst_cnt, cnt, cout);
input clk, en_cnt, rst_cnt;
output reg [2:0] cnt;
output cout;

always @(posedge clk) begin
 if (rst_cnt)
  cnt <= 3'b000;
 else if (en_cnt)
 cnt <= cnt + 3'b001;
end

assign cout = &cnt;
endmodule
//************************************************
module ROM_8x12 (addr, data_out);
    input [2:0]  addr;
    output signed [11:0] data_out;
    reg signed [11:0] rom [0:7];

    initial begin
        $readmemb("Weights.mif", rom);
    end

    assign data_out = rom[addr];
endmodule
