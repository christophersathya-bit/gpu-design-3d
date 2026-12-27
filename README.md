# GPU Design in 3D: From Logic Gates to Graphics

Verilog files for the video series. We design a small GPU one block at a time and test every block in simulation.

## Run a test

1. Install the free simulator [Icarus Verilog](https://steveicarus.github.io/iverilog/).
2. Open a terminal in the folder of the video you are watching.
3. Run all the files in that folder. For video 9, on Linux or macOS:

```
cd 09_ALU
iverilog -g2012 -o test *.v
vvp test
```

In the Windows Command Prompt, write the file names instead of `*.v`:

```
cd 09_ALU
iverilog -g2012 -o test adder4.v alu4.v tb_alu.v
vvp test
```

You should see `TESTED 1024 WRONG 0`. Videos 11 and 13 print each clock tick instead of a score.

## Folders

| Folder | What is inside |
| --- | --- |
| `01_...` to `24_...`, `Bonus_...` | The files for each video. The number is the video number |
| `broken` | Circuits with a bug on purpose. Their test should fail |
| `all_blocks` | The blocks of the final design |
| `tools/asm.py` | A small assembler: `python asm.py program.asm program.hex` |

Video 2 has no Verilog files.

Everything here is tested in simulation only. You can try it on your own FPGA board, but you will need to add the pin and clock settings for your board.

## Licence

MIT. See `LICENSE`.
