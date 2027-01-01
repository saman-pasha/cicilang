int f(short b) { switch (b) { case 0x8000: return 1; case 0xffff8000: return 2; case 0x18000: return 3; case 'a': return 4; case 1.5 > 1: return 5; } return 0; }
