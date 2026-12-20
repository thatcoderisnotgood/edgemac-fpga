# Edge AI MAC Accelerator

A compact FPGA-oriented **RTL (register-transfer level)** design for signed INT8 multiply-accumulate computation. Four parallel MAC lanes feed a 32-bit accumulator, followed by ReLU, fixed-point scaling and saturation. A Python reference model and Verilog testbenches support verification.

| Design area | Implementation |
|---|---|
| Arithmetic | Four signed 8 × 8 multiplications per enabled cycle |
| State | Signed 32-bit accumulator with synchronous reset |
| Output | 8-bit value in the range 0–127 |
| Verification | Directed tests and 100 generated cases |
| FPGA flow | Vivado synthesis snapshot for xc7a35tcpg236-1 |

## Project structure

```text
final_submission/
├── rtl/
│   ├── mac_unit.v             # Combinational multiply-add
│   ├── mac_accumulator.v      # Clocked single-lane MAC
│   ├── mac_array4.v           # Four multipliers and running sum
│   ├── relu_quant.v           # ReLU, shift and saturation
│   └── accel_top.v            # Integrated top-level RTL
├── tb/                        # Module and system testbenches
├── scripts/
│   ├── golden_model.py        # NumPy reference calculations
│   ├── gen_vectors.py         # Deterministic test vectors
│   └── plot_results.py        # Reproducible explanatory graphs
├── data/                      # Input and expected hexadecimal bytes
├── constraints/timing.xdc     # 10 ns clock constraint
├── figures/                   # Generated graphs
└── README.md
```

## Architecture and dataflow

```mermaid
flowchart LR
    A["Four INT8 A operands"] --> M["4 parallel multipliers"]
    B["Four INT8 B operands"] --> M
    M --> S["18-bit sum"]
    S --> R["32-bit accumulator"]
    C["clk / rst / en"] --> R
    R --> O["acc"]
    R --> Q["ReLU → shift → clamp"]
    Q --> V["out_val"]
```

The input ports carry four operand pairs. Multipliers and the sum are combinational. On a rising clock edge, the accumulator clears when `rst` is high, adds the sum when `en` is high, or holds its value otherwise. The activation logic responds to the registered accumulator.

```text
sum      = a0*b0 + a1*b1 + a2*b2 + a3*b3
acc_next = acc + sum                  when enabled
out_val  = 0                          when acc < 0
           min(acc >> 4, 127)         otherwise
```

The caller determines the number of enabled cycles. There is no internal start/done controller or operand memory. The accumulator wraps on overflow.

## Development flow

```mermaid
flowchart TD
    A["01 · Signed MAC arithmetic"] --> B["02 · Clocked accumulation"]
    B --> C["03 · Four-lane RTL"]
    C --> D["04 · ReLU and quantization"]
    D --> E["05 · Python reference and vectors"]
    E --> F["06 · Integrated RTL simulation"]
    F --> G["07 · FPGA synthesis and timing"]
```

### 01 · Signed MAC arithmetic

The first block, `mac_unit`, evaluates `a*b+c`. It establishes the signed arithmetic used by the larger design. The directed test applies 5, 3 and 10 to produce 25, then applies −2, 4 and −5 to produce −13.

![Single MAC simulation in Vivado](%73creenshots/%53creenshot%202026-12-15%20161728.png)

Read the waveform from left to right. The result follows the operand changes without a clock. The two values demonstrate positive and negative arithmetic.

### 02 · Clocked accumulation

The next block, `mac_acc`, adds each product to a register. This introduces state through D flip-flops (DFFs). Reset clears the stored total and enable controls when it changes.

![Single-lane accumulator simulation](%73creenshots/%53creenshot%202026-12-15%20162832.png)

The console reports 70 after four enabled products. Each rising edge contributes one product, allowing work to span multiple cycles.

### 03 · Four-lane RTL

The `mac_array4` module computes four products in parallel and sums them before the accumulator. The `use_dsp` attribute requests DSP inference for the multipliers. Vivado decides the final mapping during synthesis and implementation.

![Four-lane MAC simulation](%73creenshots/%53creenshot%202026-12-20%20105428.png)

The console shows 70 after the first group and 84 after the second. A waveform value of hexadecimal 54 represents decimal 84.

![Four-lane clock and enable timing](%73creenshots/%53creenshot%202026-12-20%20105537.png)

Trace `clk`, `rst` and `en` first. Then follow `acc` across enabled rising edges. The diagram below plots the same example as a running total.

![Accumulator versus clock event](figures/01_accumulation.png)

The horizontal axis identifies clock events. The vertical axis shows the stored integer total. The hold event leaves the result at 84.

### 04 · ReLU and quantization

The `relu_quant` block converts the raw sum into a bounded output. Negative values become zero. Nonnegative values shift right by four bits, dividing by 16 with integer truncation, and values above 127 are clamped.

![Quantization transfer function](figures/02_quantization.png)

The horizontal axis is the signed accumulator and the vertical axis is the output. The graph shows the zero region, the scaled region and saturation. The output reaches 127 at an accumulator value of 2032.

For the earlier example, 70 becomes 4 and 84 becomes 5. The activation is combinational and is connected to the accumulator by `accel_top`.

### 05 · Python reference and test vectors

The golden model calculates the same operations in Python using NumPy. Its example assertions cover accumulation, negative results and saturation. This provides a reference for the RTL testbench.

![Python reference output](%73creenshots/01_golden_model_output.png)

The terminal shows the four example results and the assertion summary. Python uses integers for the running total and does not reproduce 32-bit wraparound.

![Vector generation in the terminal](%73creenshots/%53creenshot%202026-12-20%20111347.png)

The generator writes 100 cases with four cycles per case. The captured run reports 41 zero outputs and 25 outputs at 127. Every fourth case uses larger positive operands to exercise saturation.

![Expected output by generated case](figures/03_vector_outputs.png)

The horizontal axis identifies the test case and the vertical axis shows its expected output. Gray marks zero, blue marks intermediate values and amber marks 127. The plotting script also checks all 100 expected bytes against the reference equation.

### 06 · Integrated RTL simulation

The top module connects `mac_array4` to `relu_quant`. The system testbench resets the design, applies four groups of four pairs and compares the final output to the expected byte.

![Integrated accelerator waveform](%73creenshots/%53creenshot%202026-12-20%20112622.png)

Read the control signals first, then the operands, `acc` and `out_val`. The visible `errors` signal is zero in the captured interval. The testbench console summary confirms the full run when it prints `ALL 100 TESTS PASSED`.

| Signal | Width | Role |
|---|---:|---|
| `clk` | 1 | Rising-edge clock |
| `rst` | 1 | Synchronous active-high reset |
| `en` | 1 | Accumulation enable |
| `a0`–`a3`, `b0`–`b3` | 8 each | Signed operands |
| `acc` | 32 | Signed running total |
| `out_val` | 8 | Quantized output |

### 07 · FPGA synthesis and timing

Vivado translates RTL into FPGA resources. **LUTs** implement logic functions, **D flip-flops (DFFs)** store state, and **DSP slices** can implement arithmetic. The actual resource count depends on the synthesis and implementation results.

![Vivado synthesized design and timing summary](%73creenshots/%53creenshot%202026-12-20%20121845.png)

The captured synthesized design targets `xc7a35tcpg236-1` and shows the `u_mac` and `u_act` hierarchy. The displayed worst setup slack is 7.325 ns and worst hold slack is 0.267 ns, with zero failing endpoints in the shown summary. Positive slack indicates the analyzed checks meet their constraints in this synthesis run.

The clock constraint is 10 ns, or 100 MHz. These values are synthesis-stage estimates. Placement, routing and complete I/O constraints are needed to assess board-level timing. No utilization table or post-route report is included, so LUT, FF and DSP counts are not asserted here.

## Run the project

### Requirements

- Python 3, NumPy and Matplotlib for the reference and graphs
- Icarus Verilog (`iverilog` and `vvp`) for the commands below
- Vivado for FPGA synthesis

### Reference and graphs

Run from the project root in PowerShell.

```powershell
python -m pip install numpy matplotlib
python scripts/golden_model.py
python scripts/plot_results.py
```

To regenerate the vector files, run the generator from `data` because it writes to the current directory.

```powershell
Push-Location data
python ../scripts/gen_vectors.py
Pop-Location
```

Each cycle stores `a0 a1 a2 a3 b0 b1 b2 b3` as hexadecimal bytes. Negative operands use two's complement. Each test has four cycles and one expected output.

### Integrated simulation

The checked-in testbench uses machine-specific paths. Create a local copy with paths relative to the project root.

```powershell
$tb = (Get-Content tb/tb_accel_top.v -Raw).Replace('D:/edge_ai_project/inputs.mem', 'data/inputs.mem').Replace('D:/edge_ai_project/expected.mem', 'data/expected.mem')
[System.IO.File]::WriteAllText((Join-Path (Get-Location) 'tb_accel_local.v'), $tb)
iverilog -g2012 -s tb_accel_top -o accel_sim rtl/mac_array4.v rtl/relu_quant.v rtl/accel_top.v tb_accel_local.v
vvp accel_sim
Remove-Item tb_accel_local.v, accel_sim
```

### Module simulations

```powershell
iverilog -g2012 -s tb_mac_unit -o unit_sim rtl/mac_unit.v tb/tb_mac_unit.v
vvp unit_sim
iverilog -g2012 -s tb_mac_acc -o acc_sim rtl/mac_accumulator.v tb/tb_mac_accumulator.v
vvp acc_sim
iverilog -g2012 -s tb_mac_array4 -o array_sim rtl/mac_array4.v tb/tb_mac_array4.v
vvp array_sim
iverilog -g2012 -s tb_relu_quant -o relu_sim rtl/relu_quant.v tb/tb_relu_quant.v
vvp relu_sim
```

| Testbench | Coverage |
|---|---|
| `tb_mac_unit` | Positive and negative multiply-add |
| `tb_mac_acc` | Single-lane accumulation to 70 |
| `tb_mac_array4` | Four-lane accumulation to 70 and 84 |
| `tb_relu_quant` | Negative, zero, scaled and saturated values |
| `tb_accel_top` | 100 generated end-to-end cases |

### Vivado synthesis

Create an RTL project for the target device, add `rtl/` as design sources, set `accel_top` as the top module and add `constraints/timing.xdc`. Run synthesis, then inspect the utilization and timing reports. For a board build, add device-specific pin and I/O constraints and run implementation.

## Design scope and future work

This is a parallel MAC datapath suitable for exploring an AI arithmetic building block. It has no systolic mesh, convolution scheduler or complete NPU memory system. 

Possible extensions include operand buffers, a start/busy/done controller, bias addition, configurable scaling and a streaming interface. Additional pipeline registers could improve timing at the cost of latency. Measure utilization and routed timing after any change.

