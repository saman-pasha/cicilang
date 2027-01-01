int f(int);
int c1(int a) { f(a ? 1;); return a; }
int c2(int a) { int q = (a ? 1;); return a; }
int c3(int a) { int b[4]; return b[a ? 1;]; }
int c4(int a) { int b[] = { a ? 1; }; return u; }
void c5(int a) { a = a ? 1; }
