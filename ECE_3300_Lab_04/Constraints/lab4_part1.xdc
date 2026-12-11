## ============================================================
## LAB 4 - PART 1
## REGISTER FILE APPLICATION
## Nexys A7-100T
## ============================================================


## ------------------------------------------------------------
## 100 MHz CLOCK
## ------------------------------------------------------------

set_property -dict { PACKAGE_PIN E3 IOSTANDARD LVCMOS33 } [get_ports {clk}]

create_clock -add -name sys_clk_pin -period 10.00 \
-waveform {0 5} [get_ports {clk}]


## ------------------------------------------------------------
## DATA INPUT
## SW3-SW0 -> data_w[3:0]
## ------------------------------------------------------------

set_property -dict { PACKAGE_PIN J15 IOSTANDARD LVCMOS33 } [get_ports {data_w[0]}]
set_property -dict { PACKAGE_PIN L16 IOSTANDARD LVCMOS33 } [get_ports {data_w[1]}]
set_property -dict { PACKAGE_PIN M13 IOSTANDARD LVCMOS33 } [get_ports {data_w[2]}]
set_property -dict { PACKAGE_PIN R15 IOSTANDARD LVCMOS33 } [get_ports {data_w[3]}]


## ------------------------------------------------------------
## ADDRESS
## SW10-SW4 -> address[6:0]
##
## address[0] = SW4
## address[1] = SW5
## ...
## address[6] = SW10
## ------------------------------------------------------------

set_property -dict { PACKAGE_PIN R17 IOSTANDARD LVCMOS33 } [get_ports {address[0]}]
set_property -dict { PACKAGE_PIN T18 IOSTANDARD LVCMOS33 } [get_ports {address[1]}]
set_property -dict { PACKAGE_PIN U18 IOSTANDARD LVCMOS33 } [get_ports {address[2]}]
set_property -dict { PACKAGE_PIN R13 IOSTANDARD LVCMOS33 } [get_ports {address[3]}]

set_property -dict { PACKAGE_PIN T8 IOSTANDARD LVCMOS18 } [get_ports {address[4]}]
set_property -dict { PACKAGE_PIN U8 IOSTANDARD LVCMOS18 } [get_ports {address[5]}]

set_property -dict { PACKAGE_PIN R16 IOSTANDARD LVCMOS33 } [get_ports {address[6]}]


## ------------------------------------------------------------
## ADDRESS SELECT
## SW15
##
## 0 = write address
## 1 = read address
## ------------------------------------------------------------

set_property -dict { PACKAGE_PIN V10 IOSTANDARD LVCMOS33 } [get_ports {address_select}]


## ------------------------------------------------------------
## DOWN PUSHBUTTON
## ------------------------------------------------------------

set_property -dict { PACKAGE_PIN P18 IOSTANDARD LVCMOS33 } [get_ports {BTND}]


## ============================================================
## SEVEN-SEGMENT DISPLAY
##
## sseg[6:0] = gfedcba
## Therefore:
##
## sseg[0] = CA
## sseg[1] = CB
## sseg[2] = CC
## sseg[3] = CD
## sseg[4] = CE
## sseg[5] = CF
## sseg[6] = CG
## ============================================================

set_property -dict { PACKAGE_PIN T10 IOSTANDARD LVCMOS33 } [get_ports {sseg[0]}]
set_property -dict { PACKAGE_PIN R10 IOSTANDARD LVCMOS33 } [get_ports {sseg[1]}]
set_property -dict { PACKAGE_PIN K16 IOSTANDARD LVCMOS33 } [get_ports {sseg[2]}]
set_property -dict { PACKAGE_PIN K13 IOSTANDARD LVCMOS33 } [get_ports {sseg[3]}]
set_property -dict { PACKAGE_PIN P15 IOSTANDARD LVCMOS33 } [get_ports {sseg[4]}]
set_property -dict { PACKAGE_PIN T11 IOSTANDARD LVCMOS33 } [get_ports {sseg[5]}]
set_property -dict { PACKAGE_PIN L18 IOSTANDARD LVCMOS33 } [get_ports {sseg[6]}]


## Decimal point

set_property -dict { PACKAGE_PIN H15 IOSTANDARD LVCMOS33 } [get_ports {DP}]


## ------------------------------------------------------------
## ANODES
## ------------------------------------------------------------

set_property -dict { PACKAGE_PIN J17 IOSTANDARD LVCMOS33 } [get_ports {AN[0]}]
set_property -dict { PACKAGE_PIN J18 IOSTANDARD LVCMOS33 } [get_ports {AN[1]}]
set_property -dict { PACKAGE_PIN T9 IOSTANDARD LVCMOS33 } [get_ports {AN[2]}]
set_property -dict { PACKAGE_PIN J14 IOSTANDARD LVCMOS33 } [get_ports {AN[3]}]
set_property -dict { PACKAGE_PIN P14 IOSTANDARD LVCMOS33 } [get_ports {AN[4]}]
set_property -dict { PACKAGE_PIN T14 IOSTANDARD LVCMOS33 } [get_ports {AN[5]}]
set_property -dict { PACKAGE_PIN K2 IOSTANDARD LVCMOS33 } [get_ports {AN[6]}]
set_property -dict { PACKAGE_PIN U13 IOSTANDARD LVCMOS33 } [get_ports {AN[7]}]