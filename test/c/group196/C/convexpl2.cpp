extern "C" int printf(const char *, ...);
struct S { int k; explicit operator int() const { return k; } explicit operator const char *() const { return "s"; } };
struct T { template <class U> explicit operator U() const { return U(7); } };
struct M { int i; const char *c; M(S s) : i(s), c(s) {} };
struct N { int i{S{5}}; };
int main() { S s{3}; int i(s), j{s}; const char *c(s); M m(s); N n; T t; long l(t); int *p = new int(s); auto q = int(s); long v = static_cast<long>(int(s)); printf("%d %d %s %d %s %d %ld %d %d %ld\n", i, j, c, m.i, m.c, n.i, l, *p, q, v); delete p; }
