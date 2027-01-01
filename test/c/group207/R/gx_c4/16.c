int f(unsigned char c) { switch (c) { case -1: return 1; case 0xffffff01: return 2; case 256: return 3; case 0xffffffffffffffff: return 5; } return 0; }
