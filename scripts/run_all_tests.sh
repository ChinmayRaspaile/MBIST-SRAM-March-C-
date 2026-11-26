
#!/bin/bash

set -u

mkdir -p sim waves reports

TOTAL=0
PASSED=0
FAILED=0

run_test() {
    NAME="$1"
    MARKER="$2"
    shift 2

    TOTAL=$((TOTAL + 1))

    echo ""
    echo "========================================"
    echo "Running: $NAME"
    echo "========================================"

    if ! iverilog -g2012 -o "sim/$NAME" "$@"; then
        echo "COMPILE FAILED: $NAME"
        FAILED=$((FAILED + 1))
        return
    fi

    if ! vvp "sim/$NAME" > "reports/${NAME}.log" 2>&1; then
        cat "reports/${NAME}.log"
        echo "SIMULATION FAILED: $NAME"
        FAILED=$((FAILED + 1))
        return
    fi

    cat "reports/${NAME}.log"

    if grep -Fq "$MARKER" "reports/${NAME}.log" &&
       ! grep -Eq 'TEST FAILED|COVERAGE TEST FAILED|ERROR:' \
       "reports/${NAME}.log"; then

        echo "REGRESSION STATUS: PASS"
        PASSED=$((PASSED + 1))

    else
        echo "REGRESSION STATUS: FAIL"
        FAILED=$((FAILED + 1))
    fi
}

# 1. Multi-fault detection test
run_test mbist_multifault_test \
"MULTI-FAULT TEST PASS" \
rtl/sram_model.v \
rtl/mbist_controller.v \
rtl/mbist_top.v \
tb/tb_mbist.v

# 2. Stuck-at fault coverage
run_test mbist_coverage \
"FAULT COVERAGE TEST PASS" \
rtl/sram_model.v \
rtl/mbist_controller.v \
rtl/mbist_top.v \
tb/tb_mbist_coverage.v

# 3. Transition fault detection
run_test mbist_tf_test \
"TRANSITION FAULT TEST PASS" \
rtl/sram_model_tf.v \
rtl/mbist_controller.v \
rtl/mbist_tf_top.v \
tb/tb_mbist_tf.v

# 4. Transition fault coverage
run_test mbist_tf_coverage \
"TRANSITION FAULT COVERAGE TEST PASS" \
rtl/sram_model_tf.v \
rtl/mbist_controller.v \
rtl/mbist_tf_top.v \
tb/tb_mbist_tf_coverage.v

# 5. Coupling fault detection
run_test mbist_cf_test \
"COUPLING FAULT TEST PASS" \
rtl/sram_model_cf.v \
rtl/mbist_controller.v \
rtl/mbist_cf_top.v \
tb/tb_mbist_cf.v

# 6. Coupling fault coverage
run_test mbist_cf_coverage \
"COUPLING COVERAGE TEST PASS" \
rtl/sram_model_cf.v \
rtl/mbist_controller.v \
rtl/mbist_cf_top.v \
tb/tb_mbist_cf_coverage.v

# 7. Address decoder fault detection
run_test mbist_af_test \
"ADDRESS FAULT TEST PASS" \
rtl/sram_model_af.v \
rtl/mbist_controller.v \
rtl/mbist_af_top.v \
tb/tb_mbist_af.v

# 8. Address decoder fault coverage
run_test mbist_af_coverage \
"ADDRESS COVERAGE TEST PASS" \
rtl/sram_model_af.v \
rtl/mbist_controller.v \
rtl/mbist_af_top.v \
tb/tb_mbist_af_coverage.v

# Final regression summary
echo ""
echo "========================================"
echo "       MBIST REGRESSION SUMMARY"
echo "========================================"
echo "Total Tests : $TOTAL"
echo "Passed      : $PASSED"
echo "Failed      : $FAILED"
echo "========================================"

if [ "$FAILED" -eq 0 ] && [ "$PASSED" -eq "$TOTAL" ]; then
    echo "OVERALL REGRESSION: PASS"
else
    echo "OVERALL REGRESSION: FAIL"
    exit 1
fi
