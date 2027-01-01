struct P { int x, y; };
template <class T> int f() {
  T b[] = {{1}, {2}, {3}};
  T c[2] = {{1}, {2}};
  int d[2] = {{1}, {2}};
  T e = {{1}};
  T g{{1}};
  struct { T m; } s = {{1}};
  P p = {{1}, 2};
  return 0; }
struct Q { int k[2]; };  int main() { Q q = {{{1}, 2}}; return f<int>(); }
