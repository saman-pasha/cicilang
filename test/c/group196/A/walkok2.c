int f7(int x) { asm goto("nop" : : : : l); return x; l: return 1 }
