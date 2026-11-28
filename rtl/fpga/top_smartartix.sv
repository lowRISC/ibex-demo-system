// Top level for the HelloFPGA Smart Artix board (XC7A50T-2FGG484I).
// Pins are defined in data/pins_smartartix.xdc.
module top_smartartix #(
  parameter SRAMInitFile = ""
) (
  input        IO_CLK,    // 50 MHz oscillator
  input        IO_RST_N,  // KEY3, active low
  input  [1:0] KEY,       // KEY1, KEY2 (active low)
  output [1:0] LED,       // LED1, LED2 (active high)
  output [5:0] GPO_HDR,   // spare outputs on the Bank 35 header
  input        UART_RX,
  output       UART_TX,
  input        SPI_RX,
  output       SPI_TX,
  output       SPI_SCK
);

  logic clk_sys, rst_sys_n;
  logic [7:0] gp_o;

  ibex_demo_system #(
    .GpiWidth     ( 8            ),
    .GpoWidth     ( 8            ),
    .PwmWidth     ( 12           ),
    .SRAMInitFile ( SRAMInitFile )
  ) u_ibex_demo_system (
    .clk_sys_i (clk_sys),
    .rst_sys_ni(rst_sys_n),
    .gp_i      ({6'b0, ~KEY}),  // inverted so a pressed key reads 1
    .uart_rx_i (UART_RX),

    .gp_o     (gp_o),
    .pwm_o    (),
    .uart_tx_o(UART_TX),

    .spi_rx_i (SPI_RX),
    .spi_tx_o (SPI_TX),
    .spi_sck_o(SPI_SCK),

    .trst_ni(1'b1),
    .tms_i  (1'b0),
    .tck_i  (1'b0),
    .td_i   (1'b0),
    .td_o   ()
  );

  assign LED     = gp_o[1:0];
  assign GPO_HDR = gp_o[7:2];

  clkgen_smartartix clkgen (
    .IO_CLK,
    .IO_RST_N,
    .clk_sys,
    .rst_sys_n
  );

endmodule

// 50 MHz in, 50 MHz out through the PLL (VCO = 50 * 24 = 1200 MHz).
module clkgen_smartartix (
  input  IO_CLK,
  input  IO_RST_N,
  output clk_sys,
  output rst_sys_n
);
  logic locked_pll;
  logic io_clk_buf;
  logic clk_50_buf, clk_50_unbuf;
  logic clk_fb_buf, clk_fb_unbuf;

  IBUF io_clk_ibuf (.I(IO_CLK), .O(io_clk_buf));

  PLLE2_ADV #(
    .BANDWIDTH          ("OPTIMIZED"),
    .COMPENSATION       ("ZHOLD"),
    .STARTUP_WAIT       ("FALSE"),
    .DIVCLK_DIVIDE      (1),
    .CLKFBOUT_MULT      (24),
    .CLKFBOUT_PHASE     (0.000),
    .CLKOUT0_DIVIDE     (24),
    .CLKOUT0_PHASE      (0.000),
    .CLKOUT0_DUTY_CYCLE (0.500),
    .CLKIN1_PERIOD      (20.000)
  ) pll (
    .CLKFBOUT (clk_fb_unbuf),
    .CLKOUT0  (clk_50_unbuf),
    .CLKOUT1  (), .CLKOUT2 (), .CLKOUT3 (), .CLKOUT4 (), .CLKOUT5 (),
    .CLKFBIN  (clk_fb_buf),
    .CLKIN1   (io_clk_buf),
    .CLKIN2   (1'b0),
    .CLKINSEL (1'b1),
    .DADDR    (7'h0), .DCLK (1'b0), .DEN (1'b0), .DI (16'h0),
    .DO       (), .DRDY (), .DWE (1'b0),
    .LOCKED   (locked_pll),
    .PWRDWN   (1'b0),
    .RST      (1'b0));

  BUFG clk_fb_bufg (.I(clk_fb_unbuf), .O(clk_fb_buf));
  BUFG clk_50_bufg (.I(clk_50_unbuf), .O(clk_50_buf));

  assign clk_sys   = clk_50_buf;
  assign rst_sys_n = locked_pll & IO_RST_N;
endmodule
