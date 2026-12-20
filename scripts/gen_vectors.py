import numpy as np

NUM_TESTS = 100
CYCLES = 4      # clock cycles of inputs per test
SHIFT = 4       # must match the Verilog SHIFT
rng = np.random.default_rng(1)

def relu_quant(total):
    if total < 0:
        return 0
    return min(total >> SHIFT, 127)

zeros = clamps = 0
with open("inputs.mem", "w") as fin, open("expected.mem", "w") as fexp:
    for t in range(NUM_TESTS):
        # every 4th test uses large positive values to force the clamp
        if t % 4 == 0:
            lo, hi = 10, 41
        else:
            lo, hi = -12, 13
        total = 0
        for c in range(CYCLES):
            a = rng.integers(lo, hi, size=4)
            b = rng.integers(lo, hi, size=4)
            total += int(np.sum(a.astype(np.int32) * b.astype(np.int32)))
            for v in list(a) + list(b):
                fin.write(f"{int(v) & 0xFF:02x}\n")
        out = relu_quant(total)
        zeros += (out == 0)
        clamps += (out == 127)
        fexp.write(f"{out:02x}\n")

print(f"Wrote {NUM_TESTS} tests. Outputs of 0: {zeros}, clamped at 127: {clamps}")