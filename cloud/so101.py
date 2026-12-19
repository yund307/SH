"""SO-101 cloud setup. Run from the repository root: python3 cloud/so101.py
Use --check with the environment's Python to verify without installing.
No robot or serial connection is required.
"""
import os
import shutil
import subprocess
import sys
from pathlib import Path

SPEC = "lerobot[core_scripts,feetech]==0.6.1"


def run(*args):
    subprocess.run(list(map(str, args)), check=True)


def check():
    from importlib.metadata import version

    if sys.version_info[:2] != (3, 12) or version("lerobot") != "0.6.1":
        raise SystemExit("Expected Python 3.12 and LeRobot 0.6.1")
    import scservo_sdk
    import serial
    import torch
    from lerobot.motors.feetech import FeetechMotorsBus
    from lerobot.robots.so_follower import SO101FollowerConfig
    from lerobot.teleoperators.so_leader import SO101LeaderConfig

    run(sys.executable, "-m", "pip", "check")
    print("Python", sys.version.split()[0], "LeRobot", version("lerobot"),
          "Feetech", version("feetech-servo-sdk"), "PyTorch", torch.__version__)
    print(FeetechMotorsBus.__name__, SO101FollowerConfig.__name__,
          SO101LeaderConfig.__name__, serial.__name__, scservo_sdk.__name__)


def setup():
    root = Path(__file__).resolve().parents[1]
    env = root / ".venv-so101"
    python = env / ("Scripts/python.exe" if os.name == "nt" else "bin/python")
    if not python.exists():
        if env.exists():
            raise SystemExit("Incomplete .venv-so101 directory. Inspect it before retrying.")
        base = sys.executable if sys.version_info[:2] == (3, 12) else shutil.which("python3.12")
        if base:
            run(base, "-m", "venv", env)
        elif shutil.which("uv"):
            run("uv", "venv", "--python", "3.12", "--seed", env)
        else:
            raise SystemExit("Install Python 3.12 with venv or uv first.")
        (env / ".gitignore").write_text("*\n", encoding="ascii")
    run(python, "-c", "import sys; sys.exit(sys.version_info[:2] != (3, 12))")
    if sys.platform == "linux":
        run(python, "-m", "pip", "install", "--index-url",
            "https://download.pytorch.org/whl/cpu", "torch==2.11.0", "torchvision==0.26.0")
    run(python, "-m", "pip", "install", SPEC)
    run(python, __file__, "--check")
    print("Environment ready:", python)


if __name__ == "__main__":
    if sys.argv[1:] == ["--check"]:
        check()
    elif len(sys.argv) == 1:
        setup()
    else:
        raise SystemExit("Usage: python3 cloud/so101.py [--check]")
