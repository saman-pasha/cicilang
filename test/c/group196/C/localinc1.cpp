struct Q { int z; };
template <class T> int g(T t) { struct L { T a; Q q; }; struct M { L l; L two[2]; Q q; }; M m{}; m.l.a = t; return (int)m.l.a + (int)sizeof(M); }
int f() {
  struct Q { char c; }; struct M { Q q; struct Q *p; };
  typedef struct { int k; } K; struct N { K k; M m; ::Q q; };
  union U { K k; Q q; }; struct O { U u; };
  { struct Q; struct R { Q *q; }; struct Q { double d; }; struct S { Q q; R r; }; if (sizeof(S) != 16) return -1; }
  return sizeof(M) + sizeof(N) + sizeof(O);
}
extern "C" int printf(const char *, ...);
int main() { printf("%d %d %d\n", g(3), g('a'), f()); }
