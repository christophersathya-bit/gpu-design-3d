# GPU Design in 3D: From Logic Gates to Graphics

![Stars](https://img.shields.io/github/stars/christophersathya-bit/gpu-design-3d?style=flat&color=e3b341)
![Language](https://img.shields.io/badge/language-Verilog-blue)
![Simulator](https://img.shields.io/badge/tested%20with-Icarus%20Verilog-green)
![License](https://img.shields.io/badge/license-MIT-lightgrey)

**Build a small GPU yourself, one block at a time.** These are the Verilog files for the video series. Every block comes with a test you can run in a free simulator, so you can check it works before moving on.

> ⭐ **If this helps you learn, please star the repo.** It helps other learners find it.

---

## What you'll build

```mermaid
flowchart LR
    A["Logic gates<br/>adder · counter · traffic light"] --> B["A tiny processor<br/>instructions · ALU · registers<br/>fetch & decode · load/store"]
    B --> C["Running in parallel<br/>threads · cores · if/else<br/>arbiter · cache · pipeline"]
    C --> D["Graphics<br/>framebuffer · triangle<br/>depth & shading"]
    D --> E["The whole GPU<br/>and its chip layout"]
```

No previous hardware experience is needed: the series starts from the very first circuit.

---

## The series, video by video

| Part | Video | Folder |
| --- | --- | --- |
| **Getting started** | 1. Why not a top GPU? | [01_Why_not_a_top_GPU](01_Why_not_a_top_GPU) |
| | 2. *(no Verilog files)* | – |
| | 3. Free tools | [03_Free_tools](03_Free_tools) |
| **Digital logic** | 4. Adder | [04_Adder](04_Adder) |
| | 5. Counter | [05_Counter](05_Counter) |
| | 6. Traffic light | [06_Traffic_light](06_Traffic_light) |
| **A tiny processor** | 7. Instructions | [07_Instructions](07_Instructions) |
| | 8. Assembler | [08_Assembler](08_Assembler) |
| | 9. ALU | [09_ALU](09_ALU) |
| | 10. Register file | [10_Register_file](10_Register_file) |
| | 11. Fetch and decode | [11_Fetch_and_decode](11_Fetch_and_decode) |
| | 12. Load/store unit | [12_Load_store_unit](12_Load_store_unit) |
| | 13. First program | [13_First_program](13_First_program) |
| **Running in parallel** | 14. Four threads | [14_Four_threads](14_Four_threads) |
| | 15. Two cores | [15_Two_cores](15_Two_cores) |
| | 16. If / else | [16_If_else](16_If_else) |
| | 17. Arbiter | [17_Arbiter](17_Arbiter) |
| | 18. Cache | [18_Cache](18_Cache) |
| | 19. Pipeline | [19_Pipeline](19_Pipeline) |
| **Graphics** | 20. Framebuffer | [20_Framebuffer](20_Framebuffer) |
| | 21. Triangle | [21_Triangle](21_Triangle) |
| | 22. Depth and shading | [22_Depth_and_shading](22_Depth_and_shading) |
| **The whole chip** | 23. Whole GPU | [23_Whole_GPU](23_Whole_GPU) |
| | 24. Chip layout | [24_Chip_layout](24_Chip_layout) |
| | Bonus: Tiny job | [Bonus_Tiny_job](Bonus_Tiny_job) |

---

## Run a test

1. Install the free simulator **[Icarus Verilog](https://steveicarus.github.io/iverilog/)**.
2. Open a terminal in the folder of the video you are watching.
3. Run all the files in that folder. For video 9, on Linux or macOS:

   ```bash
   cd 09_ALU
   iverilog -g2012 -o test *.v
   vvp test
   ```

   In the Windows Command Prompt, write the file names instead of `*.v`:

   ```bat
   cd 09_ALU
   iverilog -g2012 -o test adder4.v alu4.v tb_alu.v
   vvp test
   ```

You should see `TESTED 1024 WRONG 0`. Videos 11 and 13 print each clock tick instead of a score.

---

## Other folders

| Folder | What is inside |
| --- | --- |
| `broken` | Circuits with a bug on purpose. Their test should fail. Can you find the bug? |
| `all_blocks` | The blocks of the final design |
| `tools/asm.py` | A small assembler: `python asm.py program.asm program.hex` |

Everything here is tested in simulation only. You can try it on your own FPGA board, but you will need to add the pin and clock settings for your board.

---

## Questions and ideas

Stuck on a video, or found a bug? **Open an [Issue](https://github.com/christophersathya-bit/gpu-design-3d/issues).** Every question helps improve the series.

## Licence

MIT. See [LICENSE](LICENSE).
