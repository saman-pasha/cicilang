union Un { int a; double d; }; union Un un; int f(int); int *g(void) { return un; } int main(void) { int x = un; int *p; p = un; f(un); un = 3; union Un u2 = 4; double d = un; return x + un; }
