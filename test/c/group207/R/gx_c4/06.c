int f(int l) { switch (l) { case 0x100000000: return 1; case 0xffffffffffffffff: return 2; case -1: return 3; } return 0; }
