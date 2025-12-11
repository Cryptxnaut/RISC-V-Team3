import matplotlib.pyplot as plt
import numpy as np

# Load the 256-bin PDF from pdf_output.txt (one value per line)
data = []
with open("pdf_output.txt") as f:
    for line in f:
        try:
            data.append(int(line.strip()))
        except:
            pass

# Only keep the last 256 values (the real histogram)
if len(data) > 256:
    data = data[-256:]

x = np.arange(256)
y = np.array(data)

plt.figure(figsize=(10,4))
plt.plot(x, y, linewidth=2)
plt.title("PDF Output (Histogram)")
plt.xlabel("Value (0–255)")
plt.ylabel("Count")
plt.grid(True)
plt.tight_layout()

plt.savefig("pdf_plot.png")
print("Saved plot to pdf_plot.png")
plt.show()
