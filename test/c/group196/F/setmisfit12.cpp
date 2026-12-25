// a candidate's note at its last declaration before the error (1.6.214)
int g(int);
int g(long);
int g(int);
void (*p)(char) = g;
int g(int x) { return x; }
int g(long);
int f() { return g("x"); }
int g(long y) { return 2; }
