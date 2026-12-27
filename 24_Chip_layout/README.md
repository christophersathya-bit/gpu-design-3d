# The GPU as a chip layout

`chip.v` is the GPU without its memories. `tb_chip.v` runs the matrix program on it:

```
iverilog -g2012 -o test chip.v core.v decoder.v lsu.v arbiter.v tb_chip.v
vvp test
```

The layout was made with free tools: Yosys (synthesis) and OpenROAD (floor plan, placement, wiring), with the open SkyWater 130 nm library `sky130_fd_sc_hd`. `flow/` holds the scripts. Set the path of the library files at the top of each script.

| Result | Value |
| --- | --- |
| Gates after synthesis | 12,035 |
| Flip-flops | 1,498 |
| Size | 449 x 449 micrometers |
| Clock used | 100 MHz, met with time to spare (estimate before detailed wiring) |
| Wiring errors reported by OpenROAD | 0 |

The program memory and the data memory are not part of the layout. This is not ready for a factory: it still needs full design-rule, layout-versus-schematic and timing sign-off.
