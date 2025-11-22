# FPGA UART Controller (VHDL)

## 📄 Overview
A robust, synthesizable **UART (Universal Asynchronous Receiver-Transmitter)** controller implemented in VHDL. This module enables serial communication between an FPGA (e.g., **Cyclone V**) and a PC or microcontroller.

**Key Features:**
- **Configurable Baud Rate:** Generic parameter for clock frequency and baud rate.
- **Full Duplex:** Simultaneous transmission (Tx) and reception (Rx).
- **FIFO Buffering:** Optional FIFO support for data integrity.
- **Status Flags:** `tx_busy`, `rx_ready`, `rx_error`.

## 🛠️ Specifications
- **Language:** VHDL-2008
- **Target:** Intel/Altera Cyclone V (5CSEBA6U2317)
- **Tools:** Quartus II 17, Powerplay/Power Analyzer
- **Resources:** ~50 LUTs, ~40 Flip-Flops

## 🏗️ Architecture
The design consists of two main state machines:
1.  **UART_TX:** Serializes parallel data (Start bit -> 8 Data bits -> Stop bit).
2.  **UART_RX:** Oversamples the input line to detect the start bit and shift in data.

## 🚀 Simulation
A testbench `tb_uart.vhd` is provided.
1.  Open ModelSim (Intel FPGA Edition).
2.  Compile `uart.vhd` and `tb_uart.vhd`.
3.  Run simulation for 10ms.

## 📜 License
MIT License
