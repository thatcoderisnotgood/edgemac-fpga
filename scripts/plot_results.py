"""Generate explanatory figures from the checked-in vectors and RTL equations."""
from pathlib import Path

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np

ROOT = Path(__file__).resolve().parents[1]
FIG = ROOT / "figures"
FIG.mkdir(exist_ok=True)

plt.rcParams.update({
    "figure.dpi": 150, "savefig.dpi": 150, "font.size": 11,
    "axes.spines.top": False, "axes.spines.right": False,
    "axes.grid": True, "grid.alpha": 0.22,
})


def save(fig, name):
    fig.tight_layout()
    fig.savefig(FIG / name, bbox_inches="tight")
    plt.close(fig)


# Hand-worked example used by tb_mac_array4.
fig, ax = plt.subplots(figsize=(7, 3.5))
ax.step([0, 1, 2, 3], [0, 70, 84, 84], where="post", color="#2563eb", linewidth=2.5)
ax.scatter([0, 1, 2, 3], [0, 70, 84, 84], color="#2563eb", zorder=3)
ax.set(xticks=[0, 1, 2, 3], xticklabels=["Reset", "Enable 1", "Enable 2", "Hold"],
       xlabel="Clock edge / event", ylabel="Accumulator (integer)",
       title="Four-lane accumulation example", ylim=(-5, 100))
for x, y in enumerate([0, 70, 84, 84]):
    ax.annotate(str(y), (x, y), xytext=(5, 7), textcoords="offset points")
save(fig, "01_accumulation.png")

# Transfer function for SHIFT=4, sampled at integer accumulator values.
x = np.arange(-256, 2401)
y = np.clip(x >> 4, 0, 127)
fig, ax = plt.subplots(figsize=(7, 3.5))
ax.plot(x, y, color="#0f766e", linewidth=2)
ax.axvline(0, color="#64748b", linestyle="--", linewidth=1)
ax.axvline(2032, color="#b45309", linestyle="--", linewidth=1, label="Output reaches 127")
ax.set(xlabel="Signed accumulator value", ylabel="Quantized output",
       title="ReLU and quantization transfer function")
ax.legend(loc="upper left")
save(fig, "02_quantization.png")

# Compare the reference equation against every checked-in expected byte.
def read_bytes(path):
    return np.array([int(line.strip(), 16) for line in path.read_text().splitlines()
                     if line.strip()], dtype=np.int64)


raw = read_bytes(ROOT / "data/inputs.mem")
expected = read_bytes(ROOT / "data/expected.mem")
signed = np.where(raw >= 128, raw - 256, raw)
groups = signed.reshape(len(expected), 4, 8)
totals = (groups[:, :, :4] * groups[:, :, 4:]).sum(axis=(1, 2))
calculated = np.clip(totals >> 4, 0, 127)
if not np.array_equal(calculated, expected):
    raise ValueError("Vector outputs differ from the SHIFT=4 reference")

fig, ax = plt.subplots(figsize=(8, 3.7))
colors = np.where(expected == 127, "#b45309", np.where(expected == 0, "#64748b", "#2563eb"))
ax.bar(np.arange(1, len(expected) + 1), expected, color=colors, width=0.85)
ax.set(xlabel="Generated test case", ylabel="Expected output (integer)",
       title="Expected outputs across the checked-in vector set", ylim=(0, 135))
from matplotlib.patches import Patch
ax.legend(handles=[Patch(color="#64748b", label="Zero"),
                   Patch(color="#2563eb", label="Intermediate"),
                   Patch(color="#b45309", label="127")], loc="upper right")
save(fig, "03_vector_outputs.png")
print(f"Generated three figures. {len(expected)} reference outputs match the vectors.")
