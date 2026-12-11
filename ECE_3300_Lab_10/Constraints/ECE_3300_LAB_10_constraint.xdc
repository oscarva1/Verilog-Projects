
## Lab 10 - Morse Decoder Application
## Nexys A7-100T FPGA

## =====================================
## 100 MHz Clock
## =====================================

set_property -dict {PACKAGE_PIN E3 IOSTANDARD LVCMOS33} [get_ports {clk}]
create_clock -add -name sys_clk_pin -period 10.00 -waveform {0 5} [get_ports {clk}]


## =====================================
## Reset - SW0
## =====================================

set_property -dict {PACKAGE_PIN J15 IOSTANDARD LVCMOS33} [get_ports {reset_n}]


## =====================================
## Morse Input - Center Push Button
## =====================================

set_property -dict {PACKAGE_PIN N17 IOSTANDARD LVCMOS33} [get_ports {b}]


## =====================================
## Seven Segment Display
## sseg[6:0] = {a,b,c,d,e,f,g}
## =====================================

set_property -dict {PACKAGE_PIN T10 IOSTANDARD LVCMOS33} [get_ports {sseg[6]}]
set_property -dict {PACKAGE_PIN R10 IOSTANDARD LVCMOS33} [get_ports {sseg[5]}]
set_property -dict {PACKAGE_PIN K16 IOSTANDARD LVCMOS33} [get_ports {sseg[4]}]
set_property -dict {PACKAGE_PIN K13 IOSTANDARD LVCMOS33} [get_ports {sseg[3]}]
set_property -dict {PACKAGE_PIN P15 IOSTANDARD LVCMOS33} [get_ports {sseg[2]}]
set_property -dict {PACKAGE_PIN T11 IOSTANDARD LVCMOS33} [get_ports {sseg[1]}]
set_property -dict {PACKAGE_PIN L18 IOSTANDARD LVCMOS33} [get_ports {sseg[0]}]


## =====================================
## Decimal Point
## =====================================

set_property -dict {PACKAGE_PIN H15 IOSTANDARD LVCMOS33} [get_ports {DP}]


## =====================================
## Seven Segment Anodes
## =====================================

set_property -dict {PACKAGE_PIN J17 IOSTANDARD LVCMOS33} [get_ports {AN[0]}]
set_property -dict {PACKAGE_PIN J18 IOSTANDARD LVCMOS33} [get_ports {AN[1]}]
set_property -dict {PACKAGE_PIN T9 IOSTANDARD LVCMOS33} [get_ports {AN[2]}]
set_property -dict {PACKAGE_PIN J14 IOSTANDARD LVCMOS33} [get_ports {AN[3]}]
set_property -dict {PACKAGE_PIN P14 IOSTANDARD LVCMOS33} [get_ports {AN[4]}]
set_property -dict {PACKAGE_PIN T14 IOSTANDARD LVCMOS33} [get_ports {AN[5]}]
set_property -dict {PACKAGE_PIN K2 IOSTANDARD LVCMOS33} [get_ports {AN[6]}]
set_property -dict {PACKAGE_PIN U13 IOSTANDARD LVCMOS33} [get_ports {AN[7]}]


## =====================================
## Morse Decoder Output LEDs
## =====================================

## LED0 - Dot
set_property -dict {PACKAGE_PIN H17 IOSTANDARD LVCMOS33} [get_ports {dot}]

## LED1 - Dash
set_property -dict {PACKAGE_PIN K15 IOSTANDARD LVCMOS33} [get_ports {dash}]

## LED2 - Letter Gap
set_property -dict {PACKAGE_PIN J13 IOSTANDARD LVCMOS33} [get_ports {lg}]

## LED3 - Word Gap
set_property -dict {PACKAGE_PIN N14 IOSTANDARD LVCMOS33} [get_ports {wg}]


## =====================================
## 5-Bit Shift Register - LED4 to LED8
## =====================================

set_property -dict {PACKAGE_PIN R18 IOSTANDARD LVCMOS33} [get_ports {text_bits[0]}]
set_property -dict {PACKAGE_PIN V17 IOSTANDARD LVCMOS33} [get_ports {text_bits[1]}]
set_property -dict {PACKAGE_PIN U17 IOSTANDARD LVCMOS33} [get_ports {text_bits[2]}]
set_property -dict {PACKAGE_PIN U16 IOSTANDARD LVCMOS33} [get_ports {text_bits[3]}]
set_property -dict {PACKAGE_PIN V16 IOSTANDARD LVCMOS33} [get_ports {text_bits[4]}]


## =====================================
## 3-Bit Counter - LED9 to LED11
## =====================================

set_property -dict {PACKAGE_PIN T15 IOSTANDARD LVCMOS33} [get_ports {count[0]}]
set_property -dict {PACKAGE_PIN U14 IOSTANDARD LVCMOS33} [get_ports {count[1]}]
set_property -dict {PACKAGE_PIN T16 IOSTANDARD LVCMOS33} [get_ports {count[2]}]
