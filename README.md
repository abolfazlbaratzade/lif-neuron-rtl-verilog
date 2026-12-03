# LIF Spiking Neuron: RTL Design in Verilog

A hardware implementation of a **Leaky Integrate-and-Fire (LIF) spiking neuron** with 8 synaptic inputs, designed at the RTL level in Verilog. The design uses a **single shared ALU** and **no multiplier**: the leak factor is chosen so that multiplication reduces to an arithmetic right shift.

Developed as a computer-architecture course project at the University of Tehran, and verified in ModelSim.

## Neuron Model

At every time step the membrane potential is updated as:

```
V[n+1] = V[n] - (V[n] >>> 2) + sum_{j=0..7} ( W_j * S_j[n] ) + (Vrest >>> 2)

if V[n+1] >= Vth:   V[n+1] = Vrest,  S_out = 1
else:               S_out = 0
```

- `S_j[n]` is the input spike bit of synapse `j` and `W_j` is its weight (read from ROM).
- The leak factor is `alpha = 2^-2 = 0.25`, so every multiplication becomes an arithmetic right shift by 2 bits.
- All values use **12-bit signed fixed-point Q4.8** in two's complement (4 integer bits, 8 fractional bits).

## Architecture

### Datapath (`LIF_datapath`)

- One shared **12-bit ALU** with four operations: add, subtract, arithmetic shift right by 2, and compare (greater than or equal)
- **Registers:** membrane potential `Vn`, temporary register `Temp`, threshold `Vth`, rest potential `Vrest`, 8-bit input-spike register, and a spike flip-flop
- **8 x 12-bit weight ROM** loaded from `Weights.mif`
- **3-bit counter** that scans the 8 synapses, plus an 8-to-1 mux that selects the matching spike bit
- Muxes that route operands into the ALU; a synapse contributes its weight if its spike bit is 1, otherwise 0

### Controller (`LIF_controller`)

A **Moore FSM with 11 states**, written in the three-block Huffman style (state register, next-state logic, output logic):

| State | Description |
|---|---|
| `S0_IDLE` | Idle, counter reset |
| `S1_INIT` | Load `Vn` with `Vrest` |
| `S2_WAIT` | Latch the input spike vector |
| `S3_SH_V` | Compute `Vn >>> 2` into `Temp` |
| `S4_SUB_V` | `Vn = Vn - Temp` (leak) |
| `S5_ACC` | Add the weights of active synapses over 8 clock cycles |
| `S6_SH_VR` | Compute `Vrest >>> 2` into `Temp` |
| `S7_ADD_VR` | `Vn = Vn + Temp` |
| `S8_CMP` | Compare `Vn >= Vth`, store the result in the spike flip-flop |
| `S9_FIRE` | If a spike fired, reset `Vn` to `Vrest` |
| `S10_DONE` | Raise `valid` until the next input |

## Repository Structure

```
.
├── src/
│   ├── LIF_Neuron_Verilog.v     # top-level module (LIF_Neuron)
│   ├── datapath_Verilog.v       # datapath (LIF_datapath)
│   ├── controller_Verilog.v     # Moore FSM controller (LIF_controller)
│   ├── modules_Verilog.v        # muxes, registers, ALU, counter, ROM
│   └── Weights.mif              # synapse weights (8 x 12-bit, binary text)
├── tb/
│   └── LIF_TB.v                 # testbench (LIF_Neuron_tb)
├── docs/
│   └── report.pdf               # design report with schematics and results
└── README.md
```

## Simulation

The testbench `LIF_Neuron_tb` configures:

- `Vth = 12'b0001_0000_0000` (+256, which is +1.0 V)
- `Vrest = 12'b1111_1110_0110` (-26, which is about -0.1016 V)

It then applies **20 consecutive input spike vectors** and prints the spike output and membrane potential after each step.

To run in ModelSim:

```tcl
vlib work
vlog src/*.v tb/LIF_TB.v
vsim LIF_Neuron_tb
run -all
```

Make sure `Weights.mif` is in the simulation working directory, since the ROM loads it with `$readmemb("Weights.mif", rom)`.

## Results

Over the 20 test vectors the neuron fired **3 output spikes** (steps 8, 13, and 17). After each spike the potential returned to the rest value (about -0.1016 V). Between spikes the potential accumulated under strong input and decayed through the leak under weak input, as expected from the model. The full results table and the membrane-potential plot are in [`docs/report.pdf`](docs/report.pdf).

## Tools

Verilog HDL, ModelSim

## Authors

- Abolfazl Baratzade
- Nima Heydarian

University of Tehran, School of Electrical and Computer Engineering
