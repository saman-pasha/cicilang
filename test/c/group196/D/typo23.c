enum { MODE_A, MODE_B };
int f(int i) { switch (i) { case MODEA: return 1; case MODE_B: return 2; } return 0; }
