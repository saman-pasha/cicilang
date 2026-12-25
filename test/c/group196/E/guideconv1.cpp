extern "C" int printf(const char *, ...);
struct Str { const char *s; int n; Str(const char *p) : s(p), n(0) { while (p[n]) ++n; } };
template <class T> struct Box { T t; }; template <class T> Box(T) -> Box<T>; Box(const char *) -> Box<Str>;
int main() { Box b{"hello"}; Box c{4.5}; Box d{7}; Box e = {'x'}; printf("%d %g %d %d %d\n", b.t.n, c.t, d.t, e.t, (int)sizeof(e)); return 0; }
