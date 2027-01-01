int f(unsigned long l) { switch (l) { case 0x8000000000000000: return 1; case 9223372036854775808ul: return 2; case 1ul << 63: return 3; } return 0; }
