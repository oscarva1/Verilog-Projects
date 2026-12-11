
## Clock: 100 MHz
set_property PACKAGE_PIN E3 [get_ports clk]
set_property IOSTANDARD LVCMOS33 [get_ports clk]
create_clock -period 10.000 -name sys_clk [get_ports clk]

## Pushbuttons
## BTNU = Nickel
set_property PACKAGE_PIN M18 [get_ports c5]
set_property IOSTANDARD LVCMOS33 [get_ports c5]

## BTNL = Dime
set_property PACKAGE_PIN P17 [get_ports c10]
set_property IOSTANDARD LVCMOS33 [get_ports c10]

## BTNR = Quarter
set_property PACKAGE_PIN M17 [get_ports c25]
set_property IOSTANDARD LVCMOS33 [get_ports c25]

## BTND = Item Taken
set_property PACKAGE_PIN P18 [get_ports item_taken]
set_property IOSTANDARD LVCMOS33 [get_ports item_taken]

## BTNC = Reset
set_property PACKAGE_PIN N17 [get_ports reset]
set_property IOSTANDARD LVCMOS33 [get_ports reset]

## LEDs
set_property PACKAGE_PIN H17 [get_ports dispense]
set_property IOSTANDARD LVCMOS33 [get_ports dispense]

set_property PACKAGE_PIN K15 [get_ports r5]
set_property IOSTANDARD LVCMOS33 [get_ports r5]

set_property PACKAGE_PIN J13 [get_ports r10]
set_property IOSTANDARD LVCMOS33 [get_ports r10]

set_property PACKAGE_PIN N14 [get_ports r20]
set_property IOSTANDARD LVCMOS33 [get_ports r20]

## Seven-segment segments
set_property PACKAGE_PIN T10 [get_ports {seg[6]}]
set_property PACKAGE_PIN R10 [get_ports {seg[5]}]
set_property PACKAGE_PIN K16 [get_ports {seg[4]}]
set_property PACKAGE_PIN K13 [get_ports {seg[3]}]
set_property PACKAGE_PIN P15 [get_ports {seg[2]}]
set_property PACKAGE_PIN T11 [get_ports {seg[1]}]
set_property PACKAGE_PIN L18 [get_ports {seg[0]}]

set_property IOSTANDARD LVCMOS33 [get_ports {seg[*]}]

## Decimal point
set_property PACKAGE_PIN H15 [get_ports dp]
set_property IOSTANDARD LVCMOS33 [get_ports dp]

## Seven-segment anodes
set_property PACKAGE_PIN J17 [get_ports {an[0]}]
set_property PACKAGE_PIN J18 [get_ports {an[1]}]
set_property PACKAGE_PIN T9  [get_ports {an[2]}]
set_property PACKAGE_PIN J14 [get_ports {an[3]}]
set_property PACKAGE_PIN P14 [get_ports {an[4]}]
set_property PACKAGE_PIN T14 [get_ports {an[5]}]
set_property PACKAGE_PIN K2  [get_ports {an[6]}]
set_property PACKAGE_PIN U13 [get_ports {an[7]}]

set_property IOSTANDARD LVCMOS33 [get_ports {an[*]}]
