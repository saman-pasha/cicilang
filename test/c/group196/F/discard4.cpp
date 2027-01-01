extern "C" int printf(const char *, ...);
struct M { int v; int operator[](int k) const { return v + k; } }; struct CI { int k; operator int() const { return k; } }; struct CP { int *p; operator int *() const { return p; } };
struct W { int v; W operator,(const W &o) const { printf("(%d,%d) ", v, o.v); return W{v * 10 + o.v}; } }; struct AS { int v; int operator->*(int k) { return v * k; } }; struct AP { int *p; int &operator->*(int AP::*) { return *p; } };
struct D { int v; D(int k) : v(k) {} D(const D &o) : v(o.v + 100) {} ~D() { printf("~%d ", v); } D next() { return D(v + 1); } }; D mk(int k) { return D(k); } D (*fp)(int) = mk; D (*tb[2])(int) = {mk, mk};
struct F { virtual D vd() { return D(50); } D operator++() { return D(60); } }; 
int ga[4] = {1, 2, 3, 4};
template <class T> T tt(T t) { return t; }
int main() { CI c{2}; CP p{ga}; printf("%d %d %d\n", ga[c], p[1], 2[p]); W a{1}, b{2}, d{3}; printf("%d\n", (a, b, d).v); int i = 0; (i++, i++, i += 5); printf("%d\n", i); W *pw = &a; (void) pw; AS s{6}; printf("%d\n", s->*7);
  mk(1); printf("|"); fp(2); printf("|"); tb[1](3); printf("|"); F f; f.vd(); printf("|"); (&f)->vd(); ++f; printf("|"); mk(4).next(); printf("|"); for (int k = 0; k < 2; mk(10 + k), k++) printf("[%d]", k); for (int k = 0; k < 2; fp(20 + k++)) printf("<%d>", k); (void) mk(5); printf("|"); D q(9); q; (void) q; mk(6), mk(7); printf("|"); i ? mk(8) : D(9); printf("\n"); 
  int k = 0; if (mk(1), k == 0) printf("x\n"); while (mk(2), k++ < 2) ; do { mk(3); } while (k++ < 3); D(33); tt(D(34)); printf("\n"); return 0; }
