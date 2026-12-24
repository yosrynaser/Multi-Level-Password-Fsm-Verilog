# Multi-Level Password Security System

A Verilog FSM with privilege levels (User, Admin, Secure), lockout,
privilege escalation detection and session timeout.

## Run (ModelSim)
```
vlib work
vlog security_system_pro.v tb_security_system_pro.v
vsim -voptargs=+acc work.tb_security_system_pro
run -all
```

## Waveform
![Simulation waveform](waveform.png)

> Educational project. Passwords in the code are demo values.
