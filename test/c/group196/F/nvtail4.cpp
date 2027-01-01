extern "C" int printf(const char *, ...);
template <class T> long off(T *t, void *m) { return (char *) m - (char *) t; }
struct E {}; struct E2 {};
#define M(n) [[no_unique_address]] E n;
struct W { W() {} char c; M(a) M(b) M(d) }; struct Z : W { char m; }; struct Z2 { [[no_unique_address]] W w; char m; }; struct Z3 : W, E2 { [[no_unique_address]] E2 q; char m; };
struct W2 { W2() {} int i; char c; M(a) M(b) }; struct Y2 : W2 { char m; }; struct Y3 : E { M(a) char m; }; struct Y4 : Y3 { char n; }; struct Y5 : Y3 { M(z) char n; };
struct P { char c; M(a) M(b) M(d) }; struct P2 : P { char m; }; struct P3 { P3() {} M(a) M(b) M(d) }; struct P4 : P3 { char m; }; struct P5 { [[no_unique_address]] P3 p; char m; };
int main() { Z z; Z2 z2; Z3 z3; Y2 y2; Y4 y4; Y5 y5; P2 p2; P4 p4; P5 p5; printf("%zu %zu %zu %zu %zu %zu %zu %zu %zu\n", sizeof z, sizeof z2, sizeof z3, sizeof y2, sizeof y4, sizeof y5, sizeof p2, sizeof p4, sizeof p5);
  printf("%ld %ld %ld %ld %ld %ld %ld %ld %ld\n", off(&z, &z.m), off(&z2, &z2.m), off(&z3, &z3.m), off(&y2, &y2.m), off(&y4, &y4.n), off(&y5, &y5.n), off(&p2, &p2.m), off(&p4, &p4.m), off(&p5, &p5.m)); return 0; }
