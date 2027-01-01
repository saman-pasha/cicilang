// AN OBJECT OF A CLASS WITH NO COPY CONSTRUCTOR OF ITS OWN is copied by the implicit one, whatever constructor its conversion function would fit.
extern "C" int printf(const char *, ...);
struct M { long c; explicit M(long x) : c(x) {} operator double() const { return c / 100.0; } };
int f(M m) { return m.c; }
M g(M a, int k) { return M(a.c * k); }
int run3() { M a(250); M b = a; M d = g(a, 3); M e = M(270); printf("%d %d %d %d\n", f(a), (int)b.c, (int)d.c, (int)e.c); return 0; }
namespace m4 {
class M { long c; explicit M(long x) : c(x) {} public: static M mk(long x) { return M(x); } friend M operator*(M a, int k) { return M(a.c * k); } long v() { return c; } operator double() const { return c / 100.0; } };
int run() { M a = M::mk(200);
 M b = a * 3;
 return b.v() - 594; }
}
namespace m2 {
class M { long c; explicit M(long x) : c(x) {} public: static M mk(long x) { return M(x); } friend M operator*(M a, int k) { return M(a.c * k); }  friend M operator+(M a, M b) { return M(a.c + b.c); } int v() { return c; } M &operator+=(M o) { return *this = *this + o; } explicit operator bool() const { return c; } operator double() const { return c / 100.0; } };
int run() { M a = M::mk(2);
 M b = a * 3;
 M c = a + b;
 c += a;
 return b.v(); }
}
namespace m5 {
class M { long c; explicit M(long x) : c(x) {} public: M(const M &o) : c(o.c + 1) {} static M mk(long x) { return M(x); } friend M operator*(M a, int k) { return M(a.c * k); } long v() { return c; } operator double() const { return c / 100.0; } };
int by(M m) { return m.v(); }
int run() { M a = M::mk(200); M b = a * 3; M c = a; return b.v() + c.v() + by(a) - 1000; }
}
int main() { run3(); printf("%d %d %d\n", m2::run(), m4::run(), m5::run()); return 0; }
