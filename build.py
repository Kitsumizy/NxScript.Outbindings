#!/usr/bin/env python3
"""
NxScript binding builder — builds native libraries for all targets.

Usage:
    python3 build.py           # build all targets for current platform
    python3 build.py c         # build only C binding
    python3 build.py gdext     # build only GDExtension
    python3 build.py --release # optimized build

Output goes to:
    bindings/c/out/
    bindings/gdextension/out/

Requirements:
    - Haxe 4.3+
    - hxcpp (haxelib install hxcpp)
"""

import subprocess, sys, os, platform

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
RELEASE = "--release" in sys.argv

def run(cmd, cwd=None):
    print(f"\n>> {' '.join(cmd)}")
    result = subprocess.run(cmd, cwd=cwd or ROOT)
    if result.returncode != 0:
        print(f"FAILED (exit {result.returncode})")
        return False
    return True

def build_c():
    print("\n=== Building C binding ===")
    hxml = os.path.join(ROOT, "bindings", "c", "c_binding.hxml")
    cmd = ["haxe", hxml]
    if RELEASE:
        cmd += ["-D", "HXCPP_OPTIMIZE_FOR_SIZE"]
    return run(cmd)

def build_gdext():
    print("\n=== Building GDExtension binding ===")
    hxml = os.path.join(ROOT, "bindings", "gdextension", "gdext_binding.hxml")
    return run(["haxe", hxml])

targets = {
    "c":     build_c,
    "gdext": build_gdext,
}

# Which targets to build
requested = [a for a in sys.argv[1:] if not a.startswith("-")]
if not requested:
    requested = list(targets.keys())

print(f"NxScript Binding Builder")
print(f"Platform: {platform.system()}")
print(f"Targets:  {', '.join(requested)}")
print(f"Mode:     {'release' if RELEASE else 'debug'}")

ok = True
for t in requested:
    if t in targets:
        if not targets[t]():
            ok = False
            print(f"✗ {t} FAILED")
        else:
            print(f"✓ {t} built")
    else:
        print(f"Unknown target: {t}. Available: {list(targets.keys())}")

sys.exit(0 if ok else 1)
