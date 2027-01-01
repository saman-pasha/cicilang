int a(void) { return c1(1) + (c2(2) != 0) + s1(3) + v1(4) + ch(5) + c1(2); }
int c1(int x) { return x; }
char *c2(int x) { return 0; }
static int s1(int x) { return x; }
void v1(int x) { }
int ch(char x) { return x; }
int b(void) { int (*p)(int) = late; return p(3) + late(2) + sin(1.0) + strlen("a"); }
int late(int x) { return x; }
int d(void) { int z = nd; return nd(3); }
