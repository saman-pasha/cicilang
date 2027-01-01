int f(char c) { switch (c) { case 0xffffffff: return 1; case 0xffffff00: return 2; case 255: return 3; case -200: return 4; case 128: return 5; case 0xffffffffffffff80: return 6; } return 0; }
