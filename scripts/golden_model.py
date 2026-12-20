"""
Golden model of the edge AI accelerator (software reference).
Mirrors the Verilog: mac_array4 -> accumulator -> relu_quant.
"""
import numpy as np

SHIFT = 4  # must match the SHIFT parameter in relu_quant.v


def mac_array4(a, b):
    """Four parallel signed 8-bit multiplies, summed (one clock cycle)."""
    a = np.array(a, dtype=np.int32)
    b = np.array(b, dtype=np.int32)
    return int(np.sum(a * b))


def relu_quant(total, shift=SHIFT):
    """ReLU, then shift right by 'shift' and clamp to the int8 maximum (127)."""
    if total < 0:
        return 0
    return min(total >> shift, 127)


def accelerator(a_cycles, b_cycles):
    """Run several clock cycles of inputs. Returns (accumulator, final output)."""
    acc = 0
    for a, b in zip(a_cycles, b_cycles):
        acc += mac_array4(a, b)
    return acc, relu_quant(acc)


if __name__ == "__main__":
    # Test 1: 1*5 + 2*6 + 3*7 + 4*8 = 70, then 70 >> 4 = 4
    acc, out = accelerator([[1, 2, 3, 4]], [[5, 6, 7, 8]])
    print(f"Test 1: acc = {acc}, out = {out}")
    assert (acc, out) == (70, 4)

    # Test 2: two cycles, 70 + 14 = 84, then 84 >> 4 = 5
    acc, out = accelerator(
        [[1, 2, 3, 4], [1, 1, 1, 1]],
        [[5, 6, 7, 8], [2, 3, 4, 5]],
    )
    print(f"Test 2: acc = {acc}, out = {out}")
    assert (acc, out) == (84, 5)

    # Test 3: negative sum, ReLU forces the output to 0
    acc, out = accelerator([[-2, -3, 1, 0]], [[4, 5, -6, 0]])
    print(f"Test 3: acc = {acc}, out = {out}")
    assert (acc, out) == (-29, 0)

    # Test 4: large sum, output clamps at 127
    acc, out = accelerator([[40, 40, 40, 40]], [[40, 40, 40, 40]])
    print(f"Test 4: acc = {acc}, out = {out}")
    assert (acc, out) == (6400, 127)

    print("All golden-model checks passed.")