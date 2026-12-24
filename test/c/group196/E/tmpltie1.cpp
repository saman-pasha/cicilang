struct V3 { int size() const { return 3; } }; template <class T> int q(T) { return 1; } template <class T> int q(const T &) { return 2; }
int f1() { V3 a; return q(a); }
int f2() { return q(V3()); }
int f3() { return q(1); }
template <class T> int r(T &) { return 1; } template <class T> int r(T) { return 2; }
int f4() { int x = 0; return r(x); }
int f5() { return r(5); }
template <class T> int s(T &&) { return 1; } template <class T> int s(const T &) { return 2; }
int f6() { int x = 0; const int y = 0; return s(x) + s(y) + s(1); }
template <class T> int u(T, int) { return 1; } template <class T> int u(int, T) { return 2; }
int f7() { return u(1, 2); }
int f8() { return u('c', 2); }
int main() { return 0; }
