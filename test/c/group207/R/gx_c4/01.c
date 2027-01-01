int f(unsigned long l) { switch (l) { case 0x1000000000000000 ... 0x1000000000000003: return 1; case 0x0fffffffffffffff ... 0x1000000000000001: return 2; } return 0; }
