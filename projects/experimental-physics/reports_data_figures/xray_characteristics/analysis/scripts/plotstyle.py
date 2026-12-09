"""Shared matplotlib styling for the figures in analysis/plots/.

Colour choices follow the data-visualisation reference palette:

  series 1  #2a78d6  blue    - measured data
  series 2  #eb6834  orange  - the subset actually fitted, and the fitted line
  text      #0b0b0b / #52514e - all text stays ink-coloured, never a series colour

Only two series ever share one set of axes (blue + orange), which is the
adjacent pair the palette validates (worst adjacent CVD dE 9.1, normal-vision
19.6).  Where four quantities must be shown they are FACETED into small
multiples rather than overlaid, because the palette's documented all-pairs-safe
range is three slots.  Identity is never carried by colour alone: every series
also differs in marker shape and line style, so the figures survive greyscale
printing.

Figures are rendered for a printed report, so a light surface only.
"""
import matplotlib

matplotlib.use("Agg")
import matplotlib.pyplot as plt

SURFACE = "#fcfcfb"
INK = "#0b0b0b"
INK_2 = "#52514e"
GRID = "#dcdcd8"
DATA = "#2a78d6"      # series 1, blue
FIT = "#eb6834"       # series 2, orange
MUTED = "#8a8984"

RC = {
    "figure.facecolor": SURFACE,
    "axes.facecolor": SURFACE,
    "savefig.facecolor": SURFACE,
    "font.family": "DejaVu Sans",
    "font.size": 9,
    "axes.titlesize": 10,
    "axes.labelsize": 9.5,
    "axes.edgecolor": MUTED,
    "axes.labelcolor": INK,
    "axes.linewidth": 0.8,
    "axes.grid": True,
    "axes.axisbelow": True,
    "grid.color": GRID,
    "grid.linewidth": 0.6,
    "xtick.color": INK_2,
    "ytick.color": INK_2,
    "xtick.labelsize": 8.5,
    "ytick.labelsize": 8.5,
    "legend.frameon": False,
    "legend.fontsize": 8.5,
    "lines.linewidth": 1.4,
    "lines.markersize": 4.5,
    "figure.dpi": 150,
    "savefig.bbox": "tight",
}


def use():
    plt.rcParams.update(RC)


def finish(fig, path, caption=None):
    """Save a figure and report where it went."""
    if caption:
        fig.text(0.0, -0.02, caption, fontsize=7.5, color=INK_2, ha="left", va="top", wrap=True)
    fig.savefig(path)
    plt.close(fig)
    return path
