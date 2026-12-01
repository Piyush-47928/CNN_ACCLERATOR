# INT8 Quantized Parallel MAC Accelerator

Verilog RTL study of a low-precision multiply-accumulate datapath intended for CNN inference. The project explores packed signed INT8 operands, parallel MAC lanes, accumulation, requantization, controller sequencing, behavioral simulation, and Vivado synthesis.

![Conceptual sixteen-lane INT8 parallel MAC from the project presentation](docs/images/parallel-mac.png)

> **Project status:** The packed MAC top now has a data loading interface and can be exercised through its testbench. The updated RTL still needs a fresh Vivado simulation and synthesis run. FPGA implementation and hardware validation have not been completed.

## Architecture

Each 128-bit activation or weight word represents sixteen signed 8-bit values. The packed-core top reads four word pairs per run, accumulates sixteen independent signed MAC lanes, adds a per-lane bias, then rounds and saturates each lane back to INT8. The activation and weight memories have external write ports, so loading data no longer depends on testbench-only hierarchical memory access. The architecture also includes convolution and fully connected building blocks, pooling, and other CNN datapaths.

![Conceptual system architecture](docs/images/system-architecture.png)

The source tree contains more than one integration path. `cnn_accelerator` combines a controller and a 16-element processing-element array. The configured synthesis top, `multi_word_packed_core`, combines a multiword controller, packed activation/weight buffers, a parallel MAC, an accumulator, and a requantizer.

The configured top is a four-step packed MAC demonstration, not a complete CNN inference system. The additional convolution, pooling, and fully connected modules are separate RTL blocks and have their own testbenches; they are not all wired into one end-to-end network.

![RTL hierarchies shown in the project presentation](docs/images/rtl-hierarchies.png)

### Packed data and MAC lanes

The packed buses use sixteen byte lanes (`[7:0]`, `[15:8]`, ..., `[127:120]`). Each lane performs signed INT8 multiplication; products and accumulated sums are wider than the source operands. Requantization maps the accumulated values back to INT8 output lanes.

![128-bit word containing sixteen INT8 values](docs/images/int8-packed-word.png)

## Repository layout

```text
Design_Sorces.xpr                         Vivado project
Design_Sorces.srcs/sources_1/new/          Synthesizable Verilog modules
Design_Sorces.srcs/sim_1/new/              Verilog testbenches
docs/images/                               Selected figures exported from the presentation
docs/synthesis-utilization.rpt              Historical synthesis report
```

Vivado cache, simulation, hardware, and run output folders are excluded by `.gitignore`; the project file and RTL/testbench sources are kept.

The project and source folders retain their original `Design_Sorces` spelling. The core RTL includes:

- `int8_mac.v`, `parllel_mac.v`, `pe.v`, and `pe_array_16.v` for arithmetic lanes and processing elements.
- `multi_word_packed_core.v` and `multi_word_controller.v` for the packed multiword path.
- `requantizer.v`, `requantizer_array16.v`, and `relu_engine.v` for output processing.
- Convolution, pooling, fully connected, global average pooling, buffer, and window generation modules.

## Open and simulate

Open `Design_Sorces.xpr` in **AMD/Xilinx Vivado 2025.1** (the version recorded in the project presentation), then use the Flow Navigator to run a behavioral simulation. The simulation sources are under `Design_Sorces.srcs/sim_1/new/`; `tb_full_accelerator.v` is the full packed-core testbench. Individual testbenches are provided for many of the component modules.

Before asserting `start`, write the four activation and four weight words using their respective write enable, address, and data ports. Keep the write enables low while the accelerator is busy. Set `bias` to sixteen signed 32-bit lane values and `requant_shift` to the shared right-shift amount. The controller then processes addresses 0 through 3 and asserts `done` when the packed INT8 result is ready.

| Port | Direction | Width | Purpose |
| --- | --- | ---: | --- |
| `activation_write_enable`, `weight_write_enable` | Input | 1 each | Write the selected buffer when high and the core is idle |
| `activation_write_address`, `weight_write_address` | Input | 4 each | Select one of sixteen 128-bit buffer entries; addresses 0-3 are consumed |
| `activation_write_data`, `weight_write_data` | Input | 128 each | Packed word containing sixteen signed INT8 values |
| `bias` | Input | 512 | Sixteen signed 32-bit bias values, one per output lane |
| `requant_shift` | Input | 5 | Shared right shift before rounding and INT8 saturation |
| `start` | Input | 1 | Start a run after loading inputs; pulse while idle |
| `output_int8` | Output | 128 | Sixteen packed signed INT8 results |
| `busy`, `done` | Output | 1 each | Operation status |

The full testbench writes its inputs through these public ports and checks reset, busy/done sequencing, output, and a second run. A component-level packed-core test checks all sixteen output lanes. The original presentation reports 6 passes, 0 fails, and 1 timeout. That is historical evidence from the earlier setup, not a result for the updated RTL. The old testbench also used one counter for its wait loops rather than recording timeout events separately.

## Recorded results and limitations

The original test vector expects `14141414141414141414141414141414` for sixteen lanes when each word pair contains activation values 1, 2, 3, and 4 and weight values of 2, with zero bias and shift. The presentation says completion was not fully verified. The updated testbenches have not been run here because no Vivado or Verilog simulator is installed in this environment.

The included [`docs/synthesis-utilization.rpt`](docs/synthesis-utilization.rpt) is from the earlier design, before the buffer write interface was connected. It reports 5 LUTs, 10 registers, 0 DSPs, and 0 block RAMs for `multi_word_packed_core` on `xcu200-fsgd2104-2-e`; it does not describe the updated RTL. Re-run synthesis in Vivado before quoting resource figures. The presentation records no timing constraints, and place-and-route and hardware validation remain future work.

![Synthesis slide from the original presentation; this is not a report for the updated RTL](docs/images/synthesis-summary.png)

### Known work remaining

- Run both packed-core testbenches on the updated RTL in Vivado and inspect the waveforms.
- Add broader directed tests for signed corner cases, bias, rounding, saturation, and repeated runs.
- Inspect the synthesized hierarchy to confirm that the compute datapath is present.
- Add timing constraints, then run implementation and validate on hardware if a target board is available.

## Credits

Project presentation credits Piyush Sharma and Sonu Sharma, Electronics and Communication Engineering, DCRUST, Murthal. The architecture figures in `docs/images/` are PNG exports from that presentation.
