## HelloFPGA Smart Artix, XC7A50T-2FGG484I

set_property CFGBVS VCCO [current_design]
set_property CONFIG_VOLTAGE 3.3 [current_design]

## QSPI flash boot (from hellofpga flash_boot article)
set_property BITSTREAM.CONFIG.SPI_BUSWIDTH 4 [current_design]
set_property CONFIG_MODE SPIx4 [current_design]
set_property BITSTREAM.CONFIG.CONFIGRATE 50 [current_design]

## 50 MHz clock (Bank 14)
set_property -dict { PACKAGE_PIN Y18 IOSTANDARD LVCMOS33 } [get_ports { IO_CLK }]
create_clock -add -name sys_clk_pin -period 20.00 -waveform {0 10} [get_ports { IO_CLK }]

## Reset (KEY3) and user keys (Bank 14 / Bank 16)
set_property -dict { PACKAGE_PIN T20 IOSTANDARD LVCMOS33 } [get_ports { IO_RST_N }]
set_property -dict { PACKAGE_PIN E22 IOSTANDARD LVCMOS33 } [get_ports { KEY[0] }]
set_property -dict { PACKAGE_PIN G22 IOSTANDARD LVCMOS33 } [get_ports { KEY[1] }]

## LEDs
set_property -dict { PACKAGE_PIN R17 IOSTANDARD LVCMOS33 } [get_ports { LED[0] }]
set_property -dict { PACKAGE_PIN P16 IOSTANDARD LVCMOS33 } [get_ports { LED[1] }]

## UART2 via FT2232HL/FT4232HL (FPGA side names)
set_property -dict { PACKAGE_PIN P15 IOSTANDARD LVCMOS33 } [get_ports { UART_TX }]
set_property -dict { PACKAGE_PIN R16 IOSTANDARD LVCMOS33 } [get_ports { UART_RX }]

## Bank 35 header (3.3 V): spare GPIO outputs
set_property -dict { PACKAGE_PIN B1 IOSTANDARD LVCMOS33 } [get_ports { GPO_HDR[0] }]
set_property -dict { PACKAGE_PIN A1 IOSTANDARD LVCMOS33 } [get_ports { GPO_HDR[1] }]
set_property -dict { PACKAGE_PIN C2 IOSTANDARD LVCMOS33 } [get_ports { GPO_HDR[2] }]
set_property -dict { PACKAGE_PIN B2 IOSTANDARD LVCMOS33 } [get_ports { GPO_HDR[3] }]
set_property -dict { PACKAGE_PIN E1 IOSTANDARD LVCMOS33 } [get_ports { GPO_HDR[4] }]
set_property -dict { PACKAGE_PIN D1 IOSTANDARD LVCMOS33 } [get_ports { GPO_HDR[5] }]

## Bank 35 header: SPI (for an LCD later)
set_property -dict { PACKAGE_PIN E2 IOSTANDARD LVCMOS33 } [get_ports { SPI_SCK }]
set_property -dict { PACKAGE_PIN D2 IOSTANDARD LVCMOS33 } [get_ports { SPI_TX }]
set_property -dict { PACKAGE_PIN H2 IOSTANDARD LVCMOS33 } [get_ports { SPI_RX }]
