extern "C" int printf(const char *, ...);
struct Str { const char *s; int n; Str(const char *p) : s(p), n(0) { while (p[n]) ++n; } };
template <class T> struct Box { T t; Box(T x) : t(x) {} }; Box(const char *) -> Box<Str>;
int main() { Box c{4.5}; Box b{"hello"}; Box d(7); printf("%d %g %d\n", b.t.n, c.t, d.t); return 0; }
