int f(int x) { switch (x) { case UNDEF: return 1; } return 0; }
int g(int x) { switch (x) { case 1 ... UND2: return 2; case UNF(3): return 3; } return 0; }
