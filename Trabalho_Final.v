/****************************************************************************** 
(c) 2023, 2024, 2025 Andre Reis - UFRGS - InPlace 
Module name : saci_pitanga
Description : SACI microprocessor, made by instantiating different modules
******************************************************************************/
module saci_pitanga(clk, rst
//, OutAC, OutPC, OutREM
//, oselPC, oenPC, oselMEM, oenREM, owrite, oopULA, oenAC
//, oDregPC, oQregPC, oPCm1, oQrem
, oEndMem_MS
//, oOutMem, oDregAC, oQregAC
, d3Out, d2Out, d1Out, d0Out
, oEA

);
    input       clk;        // relógio do sistema (clock)
    input       rst;        // reset
    
    //output      blk;        // saída de relógio (para piscar led)

// Sinais de Dados
    //output [7:0] OutAC;   // sair o valor do acumulador para debugar
	 //output [7:0] OutPC;   // sair o valor do PC para debugar
	 //output [7:0] OutREM;   // sair o valor do REM para debugar
    //output [7:0] resultado;   // resultado da memoria, para debugar
	 
	 //output	oselPC;
	 //output	oenPC;
	 //output	oselMEM;
	 //output	oenREM;
	 //output	owrite;
	 //output	oopULA;
	 //output	oenAC;
	 
	 output [2:0] oEA;
	 
	 //output [7:0] oDregPC; // entrada do PC
	 //output [7:0] oQregPC; // saida do PC
	 //output [7:0] oPCm1; // saida do incrementador
	 //output [7:0] oQrem; // saida do REM
	 //output [6:0] oEndMem_7s; // endereço da memoria
	 output oEndMem_MS;
	 //output [7:0] oOutMem; // saida da memoria
	 //output [7:0] oDregAC; // entrada do AC
	 //output [7:0] oQregAC; // saida do AC
	 output [6:0] d3Out, d2Out, d1Out, d0Out; // O que foi escrito na memória
	 wire [7:0] wMem128;
	 
	 
    wire SelPC, EnPC, EnRIM, SelMem, Write, EnAC, EnROU, SelOU, z,
    zacc, nacc;
	 assign z=1'b0;
     wire [3:0] OpULA, OpUlaReg;
	 wire [7:0] DregPC; // entrada do PC
	 wire [7:0] QregPC; // saida do PC
	 wire [7:0] PCm1; // saida do incrementador
	 wire [7:0] Qrim; // saida do REM
	 wire [7:0] EndMem; // endereço da memoria
	 wire [7:0] OutMem; // saida da memoria
	 wire [7:0] DregAC; // entrada do AC
	 wire [7:0] QregAC; // saida do AC
	 
	 //assign OutAC=QregAC;
	 //assign OutPC=QregPC;
	 //assign OutREM=Qrem;
	 
	 display7seg     disp3_PC(.in(QregPC[3:0]), .out(d3Out));
	 display7seg disp2_EndMem(.in(EndMem[3:0]), .out(d2Out));
     display7seg disp1_OutMem(.in(OutMem[3:0]), .out(d1Out));
	 display7seg    disp0_ACC(.in(QregAC[3:0]), .out(d0Out));
	 assign oEndMem_MS=EndMem[7];
	 
     mais_um_pit incrementapc(.a(QregPC), .s(PCm1));
     mux21_8b_pit muxpc(.sel(SelPC), .e1(PCm1), .e0(OutMem), .saida(DregPC));
     mux21_8b_pit muxmemoria(.sel(SelMem), .e1(QregPC), .e0(Qrim), .saida(EndMem));
     reg8_pit RIM(.clk(clk), .rst(rst), .set(z), .cen(EnRIM), .d(OutMem), .q(Qrim));
     reg8_pit PC(.clk(clk), .rst(rst), .set(z), .cen(EnPC), .d(DregPC), .q(QregPC));
     reg8_pit_acc AC(.clk(clk), .rst(rst), .set(z), .cen(EnAC), 
                     .d(DregAC), .q(QregAC), .z(zacc), .n(nacc));
     memoria_pit memoria_saci(.write(Write), .clk(clk), .rst(rst), .address(EndMem), 
										.din(QregAC), .dout(OutMem), .oMem128(wMem128));
     ula_pit ula_saci(.a(OutMem), .b(QregAC), .op(OpULA), .s(DregAC));
     mux21_4b_pit muxOpULA(.sel(SelOU), .e1(OpUlaReg), 
                           .e0(OutMem[3:0]), .saida(OpULA));
	reg4 regOpULA(.d(OutMem[3:0]), .clk(clk), .rst(rst), 
                  .set(z), .enable(EnROU), .q(OpUlaReg));		
	meControleSACI controle(.ck(clk), .r(rst), .inst(OutMem), 
            .SelPC(SelPC), .EnPC(EnPC), .SelMem(SelMem), .EnRIM(EnRIM), 
            .EnAC(EnAC), .EnROU(EnROU), .SelOU(SelOU), .Write(Write),
            .oEA(oEA), .zin(zacc), .nin(nacc));

    //assign	oselPC=SelPC;
	 //assign	oenPC=EnPC;
	 //assign	oselMEM=SelMem;
	 //assign	oenREM=EnREM;
	 //assign	owrite=Write;
	 //assign	oopULA=OpULA;
	 //assign	oenAC=EnAC;	
	 
	 
	 //assign oDregPC=DregPC; // entrada do PC
	 //assign oQregPC=QregPC; // saida do PC
	 //assign oPCm1=PCm1; // saida do incrementador
	 //assign oQrem=Qrem; // saida do REM
	 //assign oEndMem=EndMem; // endereço da memoria
	 //assign oOutMem=OutMem; // saida da memoria
	 //assign oDregAC=DregAC; // entrada do AC
	 //assign oQregAC=QregAC; // saida do AC
	 
	 

     endmodule




module meControleSACI(ck, r, inst, 
            SelPC, EnPC, SelMem, EnRIM, 
            EnAC, EnROU, SelOU, Write, oEA, zin, nin);
input ck, r, zin, nin;
input [7:0] inst;
output SelPC, EnPC, SelMem, EnRIM, EnAC, EnROU, SelOU, Write;
output [2:0] oEA;
wire [6:0] saidas;
wire [2:0] pe;
wire [2:0] ea;
reg3 regEstado(.d(pe), .clk(ck),
                .rst(r), .set(1'b0),
                .enable(1'b1), .q(ea));
ccpe calculaPE(.inst(inst[7:4]), .ea(ea), .pe(pe));
ccsaida calculaSaida(.inst(inst[7:4]), .ea(ea), 
        .SelPC(SelPC), .EnPC(EnPC), .SelMem(SelMem), 
        .EnRIM(EnRIM), .EnAC(EnAC), .EnROU(EnROU), 
        .SelOU(SelOU), .Write(Write), .zin(zin), .nin(nin));
assign oEA = ea;
endmodule


module ccpe(inst, ea, pe);
input  [3:0] inst;
input  [2:0] ea;
output [2:0] pe;

wire i3, i2, i1, i0, ni3, ni2, ni1, ni0;
wire e2, e1, e0, ne2, ne1, ne0;

buf(i3, inst[3]);
not(ni3, inst[3]);
buf(i2, inst[2]);
not(ni2, inst[2]);
buf(i1, inst[1]);
not(ni1, inst[1]);
buf(i0, inst[0]);
not(ni0, inst[0]);

buf(e2, ea[2]);
not(ne2, ea[2]);
buf(e1, ea[1]);
not(ne1, ea[1]);
buf(e0, ea[0]);
not(ne0, ea[0]);

wire est000; // Flag para identificar o estado de busca
and(est000, ne2, ne1, ne0);

// Parte A: Calcula próximo estado a partir da instrução dada, caso seja o estado de busca
wire pe2_A, pe1_A, pe0_A;

// Equações Mínimas
wire f1, f2, f3, f4;

// pe0_A = (i2 * !i0) + i3
and(f1, i2, ni0);
or(pe0_A, f1, i3);

// pe1_A = (i2 * i0) + (i2 * i1) + (i3 * i1)
and(f2, i2, i0);
and(f3, i2, i1);
and(f4, i3, i1);
or(pe1_A, f2, f3, f4);

// pe2_A = i2
buf(pe2_A, i2);

// Parte B: Calcula próximo estado caso não seja o estado 000
wire pe1_B, pe2_B;

// Equações Mínimas
and(pe1_B, ne2, ne1, e0);
and(pe2_B, ne2, e1, e0);

// pe = (est000 · peX_A) + peX_B
wire a2, a1, a0;
and(a2, est000, pe2_A);
and(a1, est000, pe1_A);
and(a0, est000, pe0_A);

or(pe[2], a2, pe2_B);
or(pe[1], a1, pe1_B);
buf(pe[0], a0);
endmodule

module ccsaida(inst, ea, SelPC, EnPC, SelMem, 
               EnRIM, EnAC, EnROU, SelOU, Write, zin, nin);
input [3:0] inst; 
input [2:0] ea;
input zin, nin;
output SelPC, EnPC, SelMem, EnRIM, EnAC, EnROU, SelOU, Write;

wire e0, e1, e2;
wire ne0, ne1, ne2;
buf(e0, ea[0]);
not(ne0, ea[0]);
buf(e1, ea[1]);
not(ne1, ea[1]);
buf(e2, ea[2]);
not(ne2, ea[2]);

wire i1, ni0, ni1, ni2, ni3, nzin, nnin;
buf(i1, inst[1]);
not(ni0, inst[0]);
not(ni1, inst[1]);
not(ni2, inst[2]);
not(ni3, inst[3]);
not(nzin, zin);
not(nnin, nin);

wire f1, f2;

// ======== Moore - Saída depende somente do Estado Atual ========
// Equações Mínimas
// SelOU = e1 + e2
or(SelOU, e2, e1);

// EnROU = !e2 * !e1 * !e0
and(EnROU, ne2, ne1, ne0);

// Write = e2 * !e1 * !e0
and(Write, e2, ne1, ne0);

// SelMem = (!e2 * !e1) + e0 + (e2 * e1)
and(f1, ne2, ne1);
and(f2, e2, e1);
or(SelMem, f1, f2, e0);

// EnRIM = !e2 * e0
and(EnRIM, ne2, e0);
// =============================================================

// ======== Mealy - Saída depende do Estado Atual e das Entradas ========
// Equações Mínimas

wire w1, w2, w3, w4, w5, w6;

// SelPC = (e1 * e0 * !nin) + (!e0 * !zin) + !e2
and(w1, e1, e0, nnin);
and(w2, ne0, nzin);
or(SelPC, w1, w2, ne2);

// EnPC = e0 + (e2 * e1) + (!e2 * !e1 * !HLT)
wire h, nh; 

and(h, ni3, ni2, i1, ni0); // HLT = !i3 * !i2 * i1 * !i0
not(nh, h);

and(w3, e2, e1);
and(w4, ne2, ne1, nh);
or(EnPC, w3, w4, e0);

// EnAC = (!e2 * e1 * !e0) + (!e2 * !e0 * N)

wire N; // N = !i3 * !i2 * !i1 * !i0 (opcode = 0000)

and(N, ni3, ni2, ni1, ni0);

and(w5, ne2, e1, ne0);
and(w6, ne2, ne0, N);
or(EnAC, w5, w6);

// =============================================================
endmodule



module reg3(d, clk, rst, set, enable, q);
// Sinais de Controle
    input       [2:0] d;          // entrada D
    input       clk;        // relógio do sistema (clock)
    input       rst;        // reset, zera saida q
    input       set;        // set, seta a saida para 1
    input       enable;        // habilita o relogio  
    output      [2:0] q;        // saida do bit memorizado internamente
// ffdrse bitn(.d(), .clk(), .rst(), .set(), .enable(), .q()); chamada vazia, didatica
ffdrse bit0(.d(d[0]), .clk(clk), .rst(rst), .set(set), .enable(enable), .q(q[0]));
ffdrse bit1(.d(d[1]), .clk(clk), .rst(rst), .set(set), .enable(enable), .q(q[1]));
ffdrse bit2(.d(d[2]), .clk(clk), .rst(rst), .set(set), .enable(enable), .q(q[2]));
endmodule


module reg4(d, clk, rst, set, enable, q);
// Sinais de Controle
    input       [3:0] d;          // entrada D
    input       clk;        // relógio do sistema (clock)
    input       rst;        // reset, zera saida q
    input       set;        // set, seta a saida para 1
    input       enable;        // habilita o relogio  
    output      [3:0] q;        // saida do bit memorizado internamente
// ffdrse bitn(.d(), .clk(), .rst(), .set(), .enable(), .q()); chamada vazia, didatica
ffdrse bit0(.d(d[0]), .clk(clk), .rst(rst), .set(set), .enable(enable), .q(q[0]));
ffdrse bit1(.d(d[1]), .clk(clk), .rst(rst), .set(set), .enable(enable), .q(q[1]));
ffdrse bit2(.d(d[2]), .clk(clk), .rst(rst), .set(set), .enable(enable), .q(q[2]));
ffdrse bit3(.d(d[3]), .clk(clk), .rst(rst), .set(set), .enable(enable), .q(q[3]));
endmodule

/****************************************** (c) 2023 inPlace Design Automation
  Módulo    : ffdrse
  Descrição : flip flop tipo D para ser usado como caixa preta
******************************************************************************/
module ffdrse(d, clk, rst, set, enable, q);
// Sinais de Controle
    input       d;          // entrada D
    input       clk;        // relógio do sistema (clock)
    input       rst;        // reset, zera saida q
    input       set;        // set, seta a saida para 1
    input       enable;        // habilita o relogio  
    output      reg q;        // saida do bit memorizado internamente
    // Bloco de controle do FFD
    always@(posedge clk) begin
        if(rst)
            q <= 1'b0;   // reseta, ou seja q=0
        else if(set)
            q <= 1'b1;   // seta, ou seja q=1
        else if (enable)  // so vai flip-flopear se habilitado
            q <= d;   // flip-flopeia, ou seja copia d para q
    end
endmodule


	  
/****************************************************************************** 
(c) 2023, 2024, 2025 Andre Reis - UFRGS - InPlace 
Module name : mais_um_pit
Description : This module is a combinational circuit that increments a 8-bit
              value received as input
******************************************************************************/	  	  
//mais_um incrementapc(.a(), .s());
module mais_um_pit(a, s);
	
    input [7:0]	a;
    output[7:0]	s;
	 
	 assign s = a+1;
	 
	 
endmodule


/****************************************************************************** 
(c) 2023, 2024, 2025 Andre Reis - UFRGS - InPlace 
Module name : mux21_8b_pit
Description : This module is a 2-input multiplexer. Data is 8-bit wide.
              It is a combinational circuit. 
******************************************************************************/
//mux21_8b muxpc(.sel(), .e1(), .e0(), .saida(fio_pctem_1));
module mux21_8b_pit(sel, e1, e0, saida);
	
	 input	sel;
    input [7:0]	e1;
	 input [7:0]	e0;
    output[7:0]	saida;
	 
	 assign saida =(sel) ? e1 :  e0;
	 
	 
endmodule


/****************************************************************************** 
(c) 2023, 2024, 2025 Andre Reis - UFRGS - InPlace 
Module name : mux21_4b_pit
Description : This module is a 2-input multiplexer. Data is 4-bit wide.
              It is a combinational circuit. 
******************************************************************************/
//mux21_4b_pit muxOpULA(.sel(), .e1(), .e0(), .saida());
module mux21_4b_pit(sel, e1, e0, saida);
	 input	sel;
    input [3:0]	e1;
	 input [3:0]	e0;
    output[3:0]	saida;
	 assign saida =(sel) ? e1 :  e0; 
endmodule

	  
/****************************************************************************** 
(c) 2023, 2024, 2025 Andre Reis - UFRGS - InPlace 
Module name : reg8_pit
Description : This module is a 8-bit register. It is a sequential circuit.
******************************************************************************/	  
//reg8 REM(.clk(), .rst(), .set(), .cen(), .d(), .q());
module reg8_pit(clk, rst, set, cen, d, q);
    input clk, rst, set, cen;
	 input [7:0] d;
    output reg [7:0] q;

    always@(posedge clk, posedge rst) begin
        if(rst)
            q <= 8'b00000000;
        else if(set)
            q <= 8'b11111111;
        else if(cen)
            q <= d;
        else
            q <= q;
    end
endmodule
	  

/****************************************************************************** 
(c) 2023, 2024, 2025 Andre Reis - UFRGS - InPlace 
Module name : reg8_pit
Description : This module is a 8-bit register. It is a sequential circuit.
******************************************************************************/	  
//reg8 REM(.clk(), .rst(), .set(), .cen(), .d(), .q());
module reg8_pit_acc(clk, rst, set, cen, d, q, z, n);
    input clk, rst, set, cen;
	 input [7:0] d;
    output reg [7:0] q;
    output z, n;

    always@(posedge clk, posedge rst) begin
        if(rst)
            q <= 8'b00000000;
        else if(set)
            q <= 8'b11111111;
        else if(cen)
            q <= d;
        else
            q <= q;
    end
    assign n = q[7];
    assign z= (q==8'b00000000);
endmodule


/****************************************************************************** 
(c) 2023, 2024, 2025 Andre Reis - UFRGS - InPlace 
Module name : memoria_pit
Description : 1) This module is partly combinational, partly sequential.
              2) The program ROM is combinational, it comes from module 
                 rom_prog_pit, which is instantiated.
              3) The program RAM is sequential, it is made by 
                 instantiating a 8-bit register defined in module reg8_pit
              4) The ROM and RAM are multiplexed by the highes bit in memory
                 address. This is done by instantiating mux21_8b_pit
******************************************************************************/	  
module memoria_pit(
    input write,
	 input clk,
	 input rst,
    input [7:0] address,      // 8-bit register input
	 input [7:0] din,
    output  [7:0] dout,
	 output  [7:0] oMem128
	 );   // 8-bit register output

	wire [7:0] saida_rom;
	wire [7:0] saida_ram;
	wire enable;
	wire zero, nrst;
	not (nrst, rst);
	and (zero, nrst, rst);
	and(enable, address[7], write);
   rom_prog_pit rp(.address(address), .content(saida_rom));
	reg8_pit r(.d(din), .q(saida_ram), .clk(clk), .rst(rst), .set(), .cen(enable));
	mux21_8b_pit m8b(.e0(saida_rom), .e1(saida_ram), .sel(address[7]), .saida(dout));
	
	assign oMem128 = saida_ram;
 
endmodule

/****************************************************************************** 
(c) 2023, 2024, 2025 Andre Reis - UFRGS - InPlace 
Module name : rom_prog_pit
Description : This is a ROM containing the program that adds 5+5 and stores 
              the result in position 128. It is a combinational circuit.
              It is made using minterms.
******************************************************************************/
module rom_prog_pit(
    
    input [7:0] address,      // 8-bit register input
    output  [7:0] content);   // 8-bit register output

assign content =
                (address == 8'b00000000)  ?   8'b10001111:
                (address == 8'b00000001)  ?   8'b00000111:
                (address == 8'b00000010)  ?   8'b10010000:
                (address == 8'b00000011)  ?   8'b00001000:
					 
                (address == 8'b00000100)  ?   8'b10111111:
                (address == 8'b00000101)  ?   8'b10000000:
                (address == 8'b00000110)  ?   8'b00101111:
                (address == 8'b00000111)  ?   8'b00000101:
                (address == 8'b00001000)  ?   8'b00000011:
					 
                
                                     8'bXXXXXXXX;

   
endmodule


/****************************************************************************** 
(c) 2023, 2024, 2025 Andre Reis - UFRGS - InPlace 
Module name : ula_pit
Description : This is a ULA that makes only two operations. It is a 
              combinational circuit. The operations are s=a+b when op=1
              and s=a when op=0
******************************************************************************/
//ula ula_saci(.a(), .b(), .op(), .s());
module ula_pit(a, b, op, s);
	
    input [7:0]	a;
	input [7:0]	b;
	input [3:0] op;
    output[7:0]	s;
	 
	 wire [7:0]	soma;
	 assign soma = a+b;
	 
	 assign s =
               (op == 4'b0000) ? a + b : //soma
               (op == 4'b0001) ? a | b : //or
               (op == 4'b0010) ? a & b : // and
               (op == 4'b0011) ? b - a : //sub
               (op == 4'b0100) ? a ^ b : //xor
               (op == 4'b0101) ? ~ b : //not
               (op == 4'b0110) ? b +  8'b00000001: //inc
               (op == 4'b0111) ? 8'b0000000 - b : //neg
                                 a;   //passa direto
	 
endmodule


/****************************************************************************** 
(c) 2023, 2024, 2025 Andre Reis - UFRGS - InPlace 
Module name : display7seg
Description : Converts 4-bits values to be shown as hexa in the 7-segments 
              display. It is a combinational circuit.
******************************************************************************/	  
module display7seg(in, out);
    input [3:0]	in;
    output[6:0]	out;
// Descrição da arquitetura
    assign out =
                (in == 4'b0000)  ?   7'b1111110:
                (in == 4'b0001)  ?   7'b0110000:
                (in == 4'b0010)  ?   7'b1101101:
                (in == 4'b0011)  ?   7'b1111001:
					 
                (in == 4'b0100)  ?   7'b0110011:
                (in == 4'b0101)  ?   7'b1011011:
                (in == 4'b0110)  ?   7'b1011111:
                (in == 4'b0111)  ?   7'b1110000:
					 
                (in == 4'b1000)  ?   7'b1111111:
                (in == 4'b1001)  ?   7'b1111011:
                (in == 4'b1010)  ?   7'b1110111:
                (in == 4'b1011)  ?   7'b0011111:
					 
                (in == 4'b1100)  ?   7'b1001110:
                (in == 4'b1101)  ?   7'b0111101:
                (in == 4'b1110)  ?   7'b1001111:
                                     7'b1000111;
					 
					 
endmodule
	  