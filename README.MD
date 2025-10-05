# 8051 PWM Generator with Frequency & Duty Control

## 📌 Introduction
This project is an Assembly program for the **8051 microcontroller**, using **Timer0 (8-bit auto-reload mode)** to generate a **PWM signal**.  
The user can select the output frequency (5 kHz or 10 kHz) and adjust the **duty cycle** via push buttons.

Typical applications:
- DC motor speed control.  
- LED dimming (brightness control).  
- Simple signal generation.  

---

## ⚙️ Features
- ✅ **PWM Frequency:** selectable between 5 kHz and 10 kHz.  
- ✅ **Duty Cycle:** adjustable from **0% to 100%**, in **10% steps**.  
- ✅ **Control via buttons**:
  - `N10K` (P3.0) → select 10 kHz PWM.  
  - `N5K` (P3.1) → select 5 kHz PWM.  
  - `NT` (P3.2) → increase duty cycle.  
  - `NG` (P3.3) → decrease duty cycle.  
- ✅ **PWM Output pins**:
  - **P2.0** → 10 kHz output.  
  - **P2.1** → 5 kHz output.  

---

## 🛠️ System Configuration
- **Microcontroller:** 8051 (or compatible such as AT89C51).  
- **Crystal frequency:** 48 MHz.  
- **Timer0:**  
  - 8-bit auto-reload mode (`TMOD = 0x02`).  
  - Interrupt period:
    - `TH0 = -40` → 10 µs (for 5 kHz PWM).  
    - `TH0 = -20` → 5 µs (for 10 kHz PWM).  

---

## 📖 Working Principle
1. **PWM generation (via Timer0 interrupt):**  
   - Counter `DUTY` decrements from 20 → 0.  
   - When `DUTY == DUTY_DAT`, the output pin goes **HIGH**.  
   - When `DUTY = 0`, reload `DUTY = 20`.  

   → This produces PWM with 20 steps (0–100% duty cycle).  

2. **Button handling:**  
   - A latch bit `NN` is used for debouncing and ensuring only one action per press.  
   - New key input is only accepted when all buttons are released.  

---

## 📊 Duty Cycle Table
| DUTY_DAT (R7) | Duty Cycle |
|---------------|------------|
| 0             | 0%         |
| 2             | 10%        |
| 4             | 20%        |
| 6             | 30%        |
| ...           | ...        |
| 20            | 100%       |

---

## 🚀 Usage
1. Compile and flash the program into an 8051 microcontroller.  
2. Connect push buttons to pins P3.0–P3.3.  
3. Observe the PWM signal at:  
   - P2.0 (10 kHz).  
   - P2.1 (5 kHz).  
4. Use an oscilloscope to verify duty cycle changes when pressing the control buttons.  


