int f(long l) { switch (l) { case -1 ... -0x7fffffffffffffff: return 1; case -0x1000000000000001: return 2; } return 0; }
