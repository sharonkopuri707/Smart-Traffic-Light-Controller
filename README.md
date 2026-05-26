# 🚦 Smart Traffic Light Controller

A Sequential Smart Traffic Light Controller for a two-road intersection built in **Verilog** for the Digital Systems Lab course at UT Dallas. Designed and developed by **Team Nerdy Nachos**.

---

## 👥 Team — Nerdy Nachos
- Sharon Kopuri
- Baasil Kaka
- Noor Suhwail
- Luc Laporte
- Eli Chou

---

## 📋 Project Overview

This is an enhanced smart traffic light controller that goes far beyond a basic red/yellow/green system. The controller manages traffic flow between a **Main Road** and a **Side Road**, operating synchronously with a system clock and transitioning between states based on clock cycles, timer comparisons, and external input signals.

---

## ✨ Features

**Normal Traffic Operation**
Cycles through Main Green → Main Yellow → Side Green → Side Yellow states with programmable timing.

**Rush Hour Mode**
Same cycle as normal operation but with different timing registers to handle increased traffic load.

**Pedestrian Crossing Support**
Dedicated pedestrian walk timing registers with a 6-bit counter for safe crossing intervals.

**Emergency Vehicle Override**
Immediately overrides normal operation to clear the road for emergency vehicles.

**Night Mode (Blinking Yellow)**
Automatically switches to blinking yellow lights during nighttime operation.

**Fault Detection Logic**
Built-in error detection and handling to catch and respond to system faults.

**Full Light Testing**
Tests each light of each color individually, including the ability to turn all lights off.

---

## 🛠️ Technical Details

**Languages & Tools**
- Verilog (Hardware Description Language)
- VHDL / SystemVerilog compatible
- FPGA Prototyping

**Why this is more complex than an ALU**
- 10-bit counter multi-bit arithmetic operations
- Memory registers for timing control
- Sequential clock-driven logic with multiple operating modes
- Control branching using multiplexers and decoders
- Error detection and handling logic
- Modular structural implementation

**System Components**
- Programmable timing registers (Green, Yellow, Pedestrian Walk)
- 6-bit counter system
- State machine with multiple operating modes
- Structural design with modular components

---

## 📁 Repository Files

| File | Description |
|---|---|
| `nerdynachos.Final.v` | Main Verilog source code |
| `nerdynachos.Final.SystemDesign.pdf` | Full system design documentation |
| `nerdynachos.ProjectDescription.Final.pdf` | Project description and requirements |
| `nerdynachos.Charter.Final.pdf` | Team charter and project plan |
| `Citations.pdf` | References and citations |
| `output.txt` | Simulation output results |

---

## 🎓 Course Information

**Course:** Digital Systems Lab (CS 4141) — UT Dallas
**Semester:** Spring 2026
**Team:** Nerdy Nachos

---

## 🏷️ Skills Demonstrated

`Verilog` `VHDL` `FPGA Prototyping` `Sequential Circuit Design` `Logic Design` `Hardware Description Language` `Digital Systems` `State Machines` `Fault Detection`
