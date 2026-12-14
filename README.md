# RTL DSP Processor for Digital Image Processing

A Verilog-based, instruction-driven DSP processor demonstrated through nine digital image processing features using a shared datapath. The project combines modular RTL, testbench-generated instruction sequences, and Python-based image preprocessing and independent result verification.

## Results

![Master image processing comparison](Images/master_image_processing_comparison.png)

| Parameter | Value |
| --- | --- |
| Input image resolution | 512 × 512 |
| Pixels per image | 262,144 |
| Input pixel depth | 4 bits (0–15) |
| Accumulator width | 12 bits |
| Instruction set | 16 operations |
| DSP instances in master simulation | 1 |
| Application feature tests | 9 |
| Processed images | 10 |
| Master RTL simulation (reported) | 9/9 PASS |
| Independent Python image verification | 10/10 PASS |
| Total verified pixel comparisons | 2,621,440 |
| Pixel restoration | Exact match with original 4-bit image |

## Architecture

The DSP uses a program memory, data memory, program counter, instruction/operand signals, control logic, and a 12-bit accumulator. The master testbench loads instruction and operand sequences into the memories of a single `DSP_TOP` instance, runs each feature, checks results and writes processed pixels to files.

```mermaid
flowchart TD
    A[Input image] --> B[Python preprocessing]
    B --> C[4-bit hexadecimal pixel memory file]
    C --> D[Verilog master testbench]
    D --> E[Instruction and operand memories]
    E --> F[Shared DSP datapath and accumulator]
    F --> G[Processed pixel files]
    G --> H[Python reconstruction and reference verification]
    B --> H
    H --> I[Image comparison results]
```

The individual image processing features are implemented through testbench-driven sequences that exercise the shared RTL, rather than through nine dedicated image processing RTL accelerators. Some application-level control and file handling take place in simulation. This project demonstrates RTL simulation and hardware reuse; it does not claim a standalone FPGA image processing system or measured hardware throughput.

## Image processing features

Here, `p` denotes a 4-bit input pixel. Arithmetic results are bounded to the valid pixel range where applicable.

| # | Feature | Default behavior | Result |
| --- | --- | --- | --- |
| 1 | Image negative | `15 - p` | [View](Images/negative_comparison.png) |
| 2 | Brightness increase | `min(p + 4, 15)` | [View](Images/brightness_increase_comparison.png) |
| 3 | Brightness decrease | `max(p - 4, 0)` | [View](Images/brightness_decrease_comparison.png) |
| 4 | Intensity scaling up | `min(2 * p, 15)` | [View](Images/intensity_scaling_up_comparison.png) |
| 5 | Intensity scaling down | `p >> 1` | [View](Images/intensity_scaling_down_comparison.png) |
| 6 | Bit-plane extraction | Extract bit 3 (MSB) | [View](Images/bit_plane_3_comparison.png) |
| 7 | Logical masking | Bitwise OR with `1010` | [View](Images/logical_or_comparison.png) |
| 8 | Pixel scrambling and restoration | 12-bit rotate right, followed by inverse rotate left | [View](Images/pixel_scrambling_comparison.png) |
| 9 | Edge detection | Horizontal adjacent-pixel absolute difference, threshold 1, enhancement ×3 using MAC, saturation at 15 | [View](Images/edge_detection_comparison.png) |

Pixel scrambling and restoration are counted as one feature with two output images. Scrambling is reversible bit manipulation, not cryptographic encryption. Edge detection is a horizontal difference method, not a full two-dimensional edge filter.

## Repository structure

```text
RTL-DSP-Processor/
├── RTL/          # DSP RTL and digital building blocks
├── Testbenches/  # Module tests, individual features and master testbench
├── Images/       # Input image and comparison results
├── Python/       # Preprocessing and postprocessing scripts
├── README.md
└── .gitignore
```

The RTL collection includes multiplexers, demultiplexers, shift registers, counters, parallel registers, ripple-carry/carry-select/carry-lookahead adders, and ALU-related logic.

## Reproducing the master simulation

### Requirements

- AMD/Xilinx Vivado with XSim
- Python 3.11 (used for the demonstrated verification)
- NumPy and Pillow

### 1. Prepare the image data

The current testbench uses absolute Windows paths under `C:/DSP_Image_Processing/`. Create that folder and copy these files into it from the repository:

- `Images/input_image.jpg`
- `Python/preprocessing.py`
- `Python/master_postprocessing.py`

Open Windows Command Prompt and run:

```cmd
cd /d C:\DSP_Image_Processing
py -3.11 -m pip install numpy pillow
py -3.11 preprocessing.py
```

The preprocessing script converts the input to grayscale, resizes it to 512 × 512, quantizes the pixels to 4 bits, and writes `input_pixels.mem` along with grayscale preview images.

### 2. Run RTL simulation

1. Create a Vivado RTL project and add the required Verilog design files from `RTL/`, including the definition of `DSP_TOP` and its dependencies.
2. Add `Testbenches/tb_IMAGE_PROCESSING_MASTER.v` as a simulation source.
3. Set `tb_IMAGE_PROCESSING_MASTER` as the simulation top.
4. Run Behavioral Simulation and select **Run All**. The testbench terminates after completion or timeout.
5. Check the console for the master verification summary and inspect the generated pixel text files in `C:\DSP_Image_Processing`.

The master testbench runs nine feature tests and writes ten processed pixel files. The individual testbenches can also be selected as simulation tops to demonstrate features separately.

### 3. Reconstruct and independently verify results

From the same Command Prompt directory:

```cmd
py -3.11 master_postprocessing.py
```

The postprocessing script reads each RTL-generated pixel file, validates pixel count and range, compares every pixel with an independent NumPy reference, reconstructs the output images and saves a master comparison PNG.

For the default configuration and demonstrated input, the successful Python run reported ten passing image comparisons and exact restoration of the original quantized image. The total is 10 × 262,144 = 2,621,440 pixel comparisons.

Keep the Python constants and testbench parameters consistent if changing the image resolution, brightness, mask, scaling, bit plane or edge detection settings. On a different OS or directory layout, update the testbench file paths accordingly. The repository omits generated Vivado project files, so a project must be created locally.

## Tools and concepts

Verilog HDL · Vivado/XSim · Digital logic design · DSP datapath · Accumulator-based processing · Instruction sequencing · Testbench verification · Fixed-width arithmetic · Python · NumPy · Pillow
