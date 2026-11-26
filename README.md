# Design and Verification of an MBIST Controller for SRAM Using March C-

## 1. Project Overview

This project implements and verifies a Memory Built-In Self-Test (MBIST) controller for a 256 × 8 behavioral SRAM using the March C- test algorithm.

The MBIST controller automatically generates memory read and write operations, compares expected and actual data, identifies memory faults, and reports test completion and failure status.

The design is implemented in Verilog and verified using Icarus Verilog and GTKWave.

## 2. Design Specifications

| Parameter | Specification |
|---|---|
| Memory type | Behavioral SRAM |
| Memory organization | 256 × 8 |
| Memory capacity | 2048 bits |
| Test algorithm | March C- |
| RTL language | Verilog |
| Simulation | Icarus Verilog |
| Waveform viewer | GTKWave |
| Reference clock | 100 MHz |
| Test operations | 2560 |

## 3. March C- Algorithm

The controller executes the following six March elements:

| Phase | Address direction | Operation |
|---|---|---|
| 1 | Ascending | Write 0 |
| 2 | Ascending | Read 0, Write 1 |
| 3 | Ascending | Read 1, Write 0 |
| 4 | Descending | Read 0, Write 1 |
| 5 | Descending | Read 1, Write 0 |
| 6 | Ascending | Read 0 |

The algorithm performs 10 memory operations per address, resulting in 2560 memory operations for a 256-word SRAM.

## 4. Fault Models

The project implements behavioral fault injection for four fault categories.

### Stuck-at faults
Tests memory cells that remain permanently at logic 0 or logic 1.

### Transition faults
Tests selected cells that fail to transition from 0 to 1 or from 1 to 0.

### Coupling faults
Models a write-induced coupling fault in which writing to an aggressor address affects a selected bit at a victim address.

### Address decoder faults
Models address aliasing in which a logical address is redirected to another physical address.

## 5. Verification Results

| Fault model | Injected | Detected | Coverage |
|---|---:|---:|---:|
| Stuck-at | 8 | 8 | 100% |
| Transition | 16 | 16 | 100% |
| Write-induced coupling | 8 | 8 | 100% |
| Address decoder aliasing | 8 | 8 | 100% |
| **Total** | **40** | **40** | **100%** |

**Note:** Coverage represents the selected injected fault instances, not exhaustive coverage of every possible SRAM fault.

## 6. Performance Analysis

| Parameter | Result |
|---|---:|
| Measured controller cycles | 2817 |
| Reference clock | 100 MHz |
| Measured test duration | 28.17 µs |
| Equivalent duration at 50 MHz | 56.34 µs |
| Equivalent duration at 25 MHz | 112.68 µs |

The equivalent durations are calculated from the measured cycle count, assuming the same cycle count at each frequency.

## 7. Project Features

- March C- MBIST controller.
- Behavioral SRAM models.
- Stuck-at fault injection.
- Transition fault injection.
- Write-induced coupling fault injection.
- Address decoder aliasing fault injection.
- Automated fault detection and coverage calculation.
- Test cycle measurement.
- Automated regression script.
- VCD waveform generation and analysis.

## 8. Tools Used

- Verilog
- Icarus Verilog
- VVP
- GTKWave
- Bash scripting
- Linux / Ubuntu WSL

## 9. Running the Regression

Execute the following commands from the project directory:

```bash
chmod +x scripts/run_all_tests.sh
./scripts/run_all_tests.sh
```

The automated regression script compiles and executes eight test cases covering fault detection, fault coverage, and multi-fault testing.

**Latest regression result: 8/8 tests passed, 0 failed.**

Simulation logs are stored in the `reports/` directory, and waveform files are generated in the `waves/` directory.

## 10. Project Structure

```text
MBIST_SRAM/
├── rtl/
│   ├── sram_model.v
│   ├── mbist_controller.v
│   ├── mbist_top.v
│   ├── sram_model_tf.v
│   ├── mbist_tf_top.v
│   ├── sram_model_cf.v
│   ├── mbist_cf_top.v
│   ├── sram_model_af.v
│   └── mbist_af_top.v
├── tb/
│   ├── tb_sram.v
│   ├── tb_mbist.v
│   ├── tb_mbist_coverage.v
│   ├── tb_mbist_tf.v
│   ├── tb_mbist_tf_coverage.v
│   ├── tb_mbist_cf.v
│   ├── tb_mbist_cf_coverage.v
│   ├── tb_mbist_af.v
│   └── tb_mbist_af_coverage.v
├── scripts/
│   └── run_all_tests.sh
├── sim/
├── waves/
├── reports/
│   └── mbist_final_report.txt
└── README.md
```

## 11. Limitations

- Verification uses behavioral SRAM models rather than a physical SRAM macro.
- Fault coverage is limited to the selected injected fault instances.
- The coupling fault model represents one specific write-induced coupling behavior.
- The address decoder model represents selected address-alias faults.
- Physical SRAM characterization, silicon validation, and industrial ATPG are outside the scope of this project.

## 12. Conclusion

The project demonstrates the design and simulation-based verification of an SRAM MBIST controller using the March C- algorithm.

Four behavioral fault models were implemented and tested. All 40 selected injected fault instances were detected in the reported coverage experiments. The automated regression completed successfully with eight passing tests and no failures. Waveform analysis provides additional verification evidence for the implementation.