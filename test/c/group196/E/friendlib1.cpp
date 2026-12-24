extern "C" int printf(const char *, ...);
namespace lib { template <class T> void sw(T &a, T &b) { printf("t "); T t = a; a = b; b = t; } }
class R { int n; public: explicit R(int c) : n(c) {} friend void sw(R &a, R &b) { printf("s "); lib::sw(a.n, b.n); } int size() const { return n; } };
int main() { R r(3), q(4); sw(r, q); printf("%d %d|\n", r.size(), q.size()); }
