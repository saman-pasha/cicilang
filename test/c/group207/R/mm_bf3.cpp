struct C1 { operator const char *() const; };
struct B { int b; };
struct M { int n(void *); int o(int *x); static int u(int *); int p(char, unsigned char); int p(int, ...); template <class T> int w(T *);
  int r(short sh, long l, C1 a, int *pi) {
    n(a);
    this->n(a);
    o(3);
    u(a);
    p(sh, l);
    w(3);
    n(3.5);
    n({3});
    o({1, 2});
    return 0; } };
int p(char, unsigned char); int p(int, ...);
int q(char, int); int q(int, ...); int q2(char, int); int q2(const char *, ...);
struct K { K(char, unsigned char); K(int, ...); };
void t(M m, short sh, long l, C1 a) {
  p(sh, l);
  m.p(sh, l);
  K k(sh, l);
  q(1, 2);
  q(sh, 2);
  q('a', 2);
  q2(sh, 2);
  q2(a, 2);
  q2("x", 2);
}
