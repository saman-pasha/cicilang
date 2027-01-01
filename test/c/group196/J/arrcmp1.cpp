// two arrays compared: a warning of the level, and what their addresses answer
int a[2], b[2]; int h[3]; struct S { int m[2]; } s, *p;
bool g() { return a == b || a != h || a < b; }
template<class T> bool t(T) { return a == b; }
bool q = t(1);
bool u(int *x, int y[2]) { return s.m == p->m; }
bool v(int *x, int y[2]) { return a == s.m; }
bool w(int *x, int y[2]) { return "a" == "b"; }
bool z(int *x, int y[2]) { return a == y; }
bool c1(int *x, int y[2]) { return a == a; }
bool c2(int *x, int y[2]) { return +a == +b; }
bool c3(int *x, int y[2]) { return a == b + 1; }
bool c4() { const char n[] = "ab"; return n == "ab"; }
int j = a == b;
