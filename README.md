# Multi-Level Password Security System

A Verilog FSM with privilege levels (User, Admin, Secure), lockout,
privilege escalation detection and session timeout.
## Privileges
| Command | Locked | User | Admin | Secure |
|---|---|---|---|---|
| READ | No | Yes | Yes | Yes |
| CONFIG | No | No | Yes | Yes |
| ERASE | No | No | No | Yes |
| LOGOUT | No | Yes | Yes | Yes |

## FSM
```mermaid
stateDiagram-v2
    [*] --> LOCKED
    LOCKED --> USER: user password
    LOCKED --> ADMIN: admin password
    USER --> ADMIN: admin password
    ADMIN --> USER: user password
    ADMIN --> SECURE: second password
    SECURE --> ADMIN: one command
    SECURE --> USER: user password
    USER --> LOCKED: logout / timeout
    ADMIN --> LOCKED: logout / timeout
    SECURE --> LOCKED: logout / timeout
    LOCKED --> BLOCKED: 3 wrong passwords
    USER --> BLOCKED: 3 wrong passwords or violations
    ADMIN --> BLOCKED: 3 wrong passwords
    SECURE --> BLOCKED: 3 wrong passwords
    BLOCKED --> LOCKED: reset
```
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
