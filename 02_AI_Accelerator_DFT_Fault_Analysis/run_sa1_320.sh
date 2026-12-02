
#!/bin/bash

set -u

passed=0
failed=0

mkdir -p results
log="results/sa1_320_results.txt"

echo "Starting 320 SA1 fault detection tests" | tee "$log"
echo "====================================" | tee -a "$log"

for pe in $(seq 0 15); do
    for bit in $(seq 0 19); do

        if ! iverilog -g2012 -s tb_sa1_one \
            -Ptb_sa1_one.FAULT_PE=$pe \
            -Ptb_sa1_one.FAULT_BIT=$bit \
            -o sa1_one \
            tb/tb_sa1_one.v hdl/*.v; then
            echo "COMPILE ERROR: PE=$pe BIT=$bit" | tee -a "$log"
            failed=$((failed + 1))
            continue
        fi

        if ! output=$(vvp sa1_one 2>&1); then
            echo "SIMULATION ERROR: PE=$pe BIT=$bit" | tee -a "$log"
            echo "$output" >> "$log"
            failed=$((failed + 1))
            continue
        fi

        expected="PASS: PE=$pe BIT=$bit detected"

        if echo "$output" | grep -Fxq "$expected"; then
            echo "$expected" >> "$log"
            passed=$((passed + 1))
        else
            echo "FAIL: PE=$pe BIT=$bit" | tee -a "$log"
            echo "$output" >> "$log"
            failed=$((failed + 1))
        fi

    done
done

total=$((passed + failed))

echo "====================================" | tee -a "$log"
echo "Total locations tested: $total" | tee -a "$log"
echo "Detected: $passed" | tee -a "$log"
echo "Failed: $failed" | tee -a "$log"

awk -v p="$passed" -v t="$total" \
    'BEGIN {printf "Detection rate: %.2f%%\n", (t ? 100*p/t : 0)}' \
    | tee -a "$log"

if [ "$passed" -eq 320 ] && [ "$failed" -eq 0 ]; then
    echo "PASS: All 320 targeted SA1 fault injections detected" | tee -a "$log"
else
    echo "FAIL: Not all targeted fault injections detected" | tee -a "$log"
    exit 1
fi
