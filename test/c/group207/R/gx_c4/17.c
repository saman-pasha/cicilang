int f(unsigned c) { switch (c) { case -1: return 1; case 0xffffffffffffffff: return 2; case 0x100000000: return 3; case -0x100000001: return 4; } return 0; }
