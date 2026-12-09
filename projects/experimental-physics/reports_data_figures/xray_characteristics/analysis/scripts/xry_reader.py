"""
Reader for LD Didactic "X-ray Apparatus" .xry measurement files.

File layout (text, CRLF):
    line 0      : "XR01" magic
    lines 2-5   : beta axis block  -> line 4 holds "<beta_min> <beta_max> ? <step> ..."
    lines 6-9   : wavelength axis block (pm)
    lines 10-13 : energy axis block (keV)
    lines 14-17 : rate axis block (1/s)
    line 18     : "<n_datasets> <n_points>"
    next n_points lines : counting rate at each angular step, one per line, tab-terminated
    following line      : "<U_start> <U_end> <I> <dt> <dbeta>"

Only the standard library is used so this module can be run anywhere.
"""
import re
from pathlib import Path


def read_xry(path):
    """Parse one .xry file. Returns a dict with the angular grid and the counting rate."""
    raw = Path(path).read_bytes().decode("latin-1").replace("\r\n", "\n")
    lines = raw.split("\n")

    # The data block is introduced by a bare "<n_datasets> <n_points>" line.
    idx = None
    for i, line in enumerate(lines):
        if i > 10 and re.fullmatch(r"\d+ \d+", line.strip()):
            idx = i
            break
    if idx is None:
        raise ValueError(f"{path}: could not locate the data block header")

    n_sets, n_points = (int(v) for v in lines[idx].split())
    rate = [float(lines[idx + 1 + k].strip().split("\t")[0]) for k in range(n_points)]

    beta_min = float(lines[4].split()[0])
    u_start, u_end, current, dwell, dbeta = (float(v) for v in lines[idx + 1 + n_points].split()[:5])
    beta = [beta_min + k * dbeta for k in range(n_points)]

    return {
        "path": str(path),
        "name": Path(path).name,
        "beta": beta,          # glancing angle / deg
        "rate": rate,          # counting rate / s^-1
        "U": u_start,          # tube high voltage / kV
        "I": current,          # emission current / mA
        "dt": dwell,           # measuring time per angular step / s
        "dbeta": dbeta,        # angular step width / deg
        "n_points": n_points,
        "n_sets": n_sets,
    }


if __name__ == "__main__":
    import sys
    for f in sorted(Path(sys.argv[1] if len(sys.argv) > 1 else ".").rglob("*.xry")):
        d = read_xry(f)
        print(f"{str(f):70s} U={d['U']:5.1f} dt={d['dt']:4.1f} dB={d['dbeta']:.2f} "
              f"N={d['n_points']:4d} beta=[{d['beta'][0]:.2f},{d['beta'][-1]:.2f}]")
