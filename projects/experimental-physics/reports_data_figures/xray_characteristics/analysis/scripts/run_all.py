"""Run the whole analysis from the raw .xry files to the figures.

    python analysis/scripts/run_all.py

Order matters: step 1 rebuilds the workbooks from the instrument files, so it
wipes the cells that steps 2-4 fill in; steps 2-4 then write them back.
"""
import runpy
import sys
from pathlib import Path

HERE = Path(__file__).parent
STEPS = ["01_xry_to_excel.py", "02_exp1_bragg.py", "03_exp1_duane_hunt.py", "04_exp2_moseley.py"]

for name in STEPS:
    print("\n" + "=" * 78)
    print("  " + name)
    print("=" * 78)
    sys.argv = [str(HERE / name)]
    runpy.run_path(str(HERE / name), run_name="__main__")
