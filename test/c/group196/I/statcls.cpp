// static locals of classes that hold an instance's object, or an own pointer: made once, destroyed after main in the reverse order (1.6.214)
#include <vector.pl>
#include <string.h>
#include <stdlib.h>
extern "C" int printf(const char *, ...);
struct bag { vector<int> v; int n; bag() : n(3) {} ~bag() { printf("~bag %d\n", (int)len(v)); } void add(int x) { push(v, x); n++; } };
struct two { bag a, b; };
template <class T> int tt(T x) { static bag b; b.add(x); return b.n; }
struct M { int go() { static bag b; b.add(2); return b.n; } };
int use2() { static bag b[2]; push(b[1].v, 5); b[0].add(3); return (int)len(b[1].v); }
int use4() { static two t; t.a.add(1); t.b.add(2); t.b.add(3); return (int)len(t.b.v); }
struct R { own char *p; int n; R() : p(0), n(0) {} ~R() { printf("~R %s\n", p ? p : "-"); free(p); } void set(const char *s) { free(p); p = strdup(s); n++; } };
struct plain { vector<int> v; int k; };
int u1(const char *s) { static R r; r.set(s); return r.n + r.p[0]; }
int u2() { static plain p; push(p.v, 5); return (int)len(p.v); }
int u3() { static bag b; b.add(2); if (b.n > 5) return 1; push(b.v, 3); return (int)len(b.v); }
void r_all() { u1("a"); u2(); u3(); u3(); printf("%d %d %d\n", u1("b"), u2(), u3()); }
int main() { r_all(); use2(); tt(1); tt(2.5); M m; m.go(); auto f = [] { static bag q; q.add(1); return q.n; }; f(); printf("%d %d %d %d %d\n", use2(), tt(2), m.go(), f(), use4()); return 0; }
