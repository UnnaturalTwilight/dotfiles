#!/usr/bin/env -S -a quickshell python
# Run the shell using dux-qt-runtime
# https://github.com/duxlabs-dev/dux-qt-runtime
import ctypes, signal, sys

signal.signal(signal.SIGINT, signal.SIG_DFL)

lib = ctypes.CDLL("libdux-qt-runtime.so.0")
lib.dqr_main.argtypes = [ctypes.c_int, ctypes.POINTER(ctypes.c_char_p)]
lib.dqr_main.restype = ctypes.c_int

args = [arg.encode() for arg in [sys.argv[0], "-c", "niri-backdrop", *sys.argv[1:]]]
argv = (ctypes.c_char_p * (len(args) + 1))(*args, None)
sys.exit(lib.dqr_main(len(args), argv))
