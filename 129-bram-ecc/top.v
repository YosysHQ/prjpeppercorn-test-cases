// Block RAM ECC: two initialized RAMs read as ROMs, data and ECC flags on top-level IOs.
// nextpnr replaces every INIT word of a RAM with ECC by its ECC codeword.

// With ECC a 40 bit RAM word holds 32 data bits on DI/DO[35:20] and [15:0].
// Bits [39:36] and [19:16] (here marked 'x') are not stored.

`timescale 1ns / 1ps

module top (
  input         clk,
  input   [1:0] addr,
  output [31:0] do40, do20,
  // ECC flags: 1 = single bit error (corrected), 2 = double bit error
  output        err1b_40, err2b_40,
  output        err1b_20, err2b_20
);

  // ---- 40K, TDP, 40 bit, ECC (one enable covers both ports), read through port A

  wire [39:0] rd40;

  CC_BRAM_40K #(
    .RAM_MODE("TDP"), .A_RD_WIDTH(40), .A_WR_WIDTH(40), .B_RD_WIDTH(40), .B_WR_WIDTH(40),
    .A_ECC_EN(1'b1), .B_ECC_EN(1'b1),
    .INIT_00({160'h0, 40'hx_CAFE_x_1111, 40'hx_CAFE_x_2222, 40'hx_9ABC_x_DEF0, 40'hx_1234_x_5678})
  ) ram40 (
    .A_CLK(clk), .A_EN(1'b1), .A_WE(1'b0), .A_ADDR({8'b0, addr, 6'b0}), .A_DI(40'b0), .A_BM(40'b0), .A_DO(rd40),
    .B_CLK(1'b0), .B_EN(1'b0), .B_WE(1'b0), .B_ADDR(16'b0), .B_DI(40'b0), .B_BM(40'b0), .B_DO(),
    .A_ECC_1B_ERR(err1b_40), .A_ECC_2B_ERR(err2b_40), .B_ECC_1B_ERR(), .B_ECC_2B_ERR()
  );

  assign do40 = {rd40[35:20], rd40[15:0]};

  // ---- 20K, SDP, 40 bit, ECC (ECC of a 20K RAM needs SDP 40 bit): read address B, read data {B_DO, A_DO}

  wire [39:0] rd20;

  CC_BRAM_20K #(
    .RAM_MODE("SDP"), .A_WR_WIDTH(40), .B_RD_WIDTH(40), .ECC_EN(1'b1),
    .INIT_00({160'h0, 40'hx_A5A5_x_5A5A, 40'hx_FFFF_x_FFFF, 40'hx_89AB_x_CDEF, 40'hx_0123_x_4567})
  ) ram20 (
    .A_CLK(clk), .A_EN(1'b0), .A_WE(1'b0), .A_ADDR(16'b0), .A_DI(20'b0), .A_BM(20'b0),
    .B_CLK(clk), .B_EN(1'b1), .B_WE(1'b0), .B_ADDR({7'b0, addr, 7'b0}), .B_DI(20'b0), .B_BM(20'b0),
    .A_DO(rd20[19:0]), .B_DO(rd20[39:20]), .ECC_1B_ERR(err1b_20), .ECC_2B_ERR(err2b_20)
  );

  assign do20 = {rd20[35:20], rd20[15:0]};

endmodule
