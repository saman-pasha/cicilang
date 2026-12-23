extern "C" int printf(const char *, ...);
template <class T> T tv() { return [](T t) { struct Q { T t; } q{t}; return q.t; }(T(1)); }
int a(int k) { return [](int t) { struct Q { int t; }; Q q{t}; return q.t; }(k); } int b(int k) { return [](int t) { union Q { int t; char c; } q{t}; int z = 2; return q.t + z; }(k); }
int c() { return [](auto a) { struct L { decltype(a) v; int g() { return (int)v; } } l{a}; static int z; return l.g() + ++z + [a] { return (int)a; }(); }(5); }
int main() { printf("%d %d %d %d %d\n", (int)tv<long>(), a(3), b(4), c(), c()); return 0; }
