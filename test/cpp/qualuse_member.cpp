struct S { static int f(int x) { return x; } int m() { return ::later(2); } };
template <class T> int t(T x) { return ::dep(x); }
int later(int x) { return x; }
int dep(int x) { return x; }
int main() { S s; return s.m() + t(1); }
