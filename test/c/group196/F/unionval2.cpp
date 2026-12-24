union Un { int a; double d; }; Un un; int f(int); struct St { int m; }; St st;
int *g() { return un; }
void f1() { int x; x = un; }
void f2() { int x = un; }
void f3() { un = 3; }
void f4() { Un u2 = 4; }
void f5() { double d; d = un; }
void f6() { st = un; }
void f7() { int *p; p = &st; }
void f8() { st = 3; }
int main() { return 0; }
