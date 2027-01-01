// static data members of reference type initialized in their class ([class.static.data]/4) (1.6.214)
extern "C" int printf(const char *, ...);
int g = 4, h = 5; int &f() { return h; } struct T { int v; T(int v) : v(v) { printf("T%d ", v); } ~T() { printf("~T%d\n", v); } }; struct P { int a, b; }; P gp = {6, 7}; int ar[3] = {1, 2, 3};
struct S { static inline int &m = g; static constexpr const int &k = g; static inline int &n = f(); static inline const T &t = T(8); static inline const int &five = 5; static inline int &pb = gp.b; static inline int (&ra)[3] = ar; static inline int &e = ar[1]; static inline const long &cv = g; static inline int &&rr = 9;
  static inline int &braced{g}; static inline int (&fn)() = *+[] { return 3; }; int mine() { return m + k; } };
template <class X> struct U { static inline X &r = g; static inline const X &z = X(); }; struct Q { static int &late; }; int &Q::late = h;
int main() { S::m++; S::n += 10; S::pb = 70; S::e = 20; S::rr++; printf("%d %d %d %d %d %d %d\n", g, S::k, h, S::t.v, S::five, gp.b, S::ra[1]); printf("%ld %d %d %d %d %d %d %d\n", S::cv, S::rr, S::braced, S::fn(), S().mine(), U<int>::r, U<int>::z, Q::late); }
