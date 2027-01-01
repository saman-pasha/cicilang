extern "C" int printf(const char *, ...);
struct D { int a; D(int x) : a(x + 1) { printf("+%d ", a); } D(const D &o) : a(o.a) { printf("c%d ", a); } ~D() { printf("~%d ", a); } }; int two() { return 2; }
struct I { static inline D d[2] = {two(), D(5)}; static inline const D e[2] = {D(6), two()}; static inline int k[2] = {1, 2}; static inline const D f = D(two()); static inline D g{two()}; };
int main() { I::k[0] = 5; printf("%d %d %d %d %d %d\n", I::d[1].a, I::e[0].a, I::k[0], I::k[1], I::f.a, I::g.a); }
