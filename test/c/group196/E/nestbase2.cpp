struct In { int w; In(int x) : w(x * 100) {} };
struct G { struct In { int w; In(int x) : w(x) {} In(int a, int b) : w(a * b) {} int over(int) { return 1; } int over(double) { return 2; } }; template <class T> struct Re { T t; Re(T x) : t(x) {} };
  int f() { struct L : In { using In::In; int over(char) { return 3; } using In::over; } l(3), m(4, 5); struct K : In { K() : In(6) {} } k; struct N : Re<int> { N() : Re<int>(7) {} } n; struct O : ::In { O() : ::In(1) {} } o; return l.w + m.w + l.over(1) + l.over('c') + l.over(2.0) + k.w + n.t + o.w; } };
int main() { return G().f(); }
