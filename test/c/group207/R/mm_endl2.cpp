#include <stdlib.h>
int f1(int a) { if (1) { return a; } else { exit(1); } }
int f2(int a) { while (1) { if (a) return 1; } }
int f3(void) { switch (1) { default: return 1; } }
int f4(int a) { switch (a) { case 1: return 1; default: exit(2); } }
int f5(int a) { do { if (a) break; return 1; } while (0); }
int f6(int a) { do { return 1; } while (a); }
int f7(int a) { { if (1) { { return a; } } } }
int f8(int a) { if (a) { if (0) a = 1; } else exit(1); }
int f9(int a) { switch (3) { case 3: { switch (a) { case 1: return 1; default: return 2; } } } }
int g1(int a) { switch (3) { case 3: while (a) { if (a > 2) break; a++; } return a; } }
int g2(int a) { if (!0 && a) return 1; else return 2; }
int g3(int a) { if (0 && a) return 1; }
int main(void) { return 0; }
