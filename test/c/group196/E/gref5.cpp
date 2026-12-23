// references of static storage that the run time binds
#include <cstdio>
#include <string>
struct B { int b; virtual ~B() { printf("~B%d ", b); } }; struct D : B { int d; D(int x) { b = x; d = x + 1; } ~D() { printf("~D%d ", d); } };
D mkd(int x) { return D(x); } D gd(1); D &rd() { return gd; } D *pd = &gd; int o = 3; int &hr() { return o; } int *po = &o; int hv() { return 11; } struct P { int x, y; }; P mp() { return {4, 5}; } P gp{1, 2}; P *ppg = &gp;
const B &b1 = mkd(20); B &b2 = rd(); B &b3 = *pd; int &i1 = pd->b; const double &cd = hr(); const int &ci = o; int &&rr = hv(); const long &cl = hv(); const P &p1 = mp(); int &px = ppg->x; const int &pm = mp().y; int &w = hr(), &w2 = w; const std::string &s = std::string("hello world, a long string indeed"); const std::string &s2 = "literal text that is long too";
std::string &&s3 = std::to_string(hv()); int &e1 = o > 2 ? o : gp.y; const int &e2 = o + 1; int &e3 = *po; int &e4 = *(&o); int &e5 = (o = 6);
namespace n { int &z = hr(); const P &q = mp(); static int &y = hr(); inline int &yy = hr(); }
struct M { static int &m; static const P &p; static int k; static int &f() { return k; } static int &g; }; int M::k = 9; int &M::m = hr(); const P &M::p = mp(); int &M::g = f();
int f(int a) { static int &r = a; static int &t = hr(); static const P &pp = mp(); static const B &bb = mkd(30); static int &&rv = hv() + a; t++; rv++; return pp.x + bb.b + rv; }
template <class T> T &get() { static T &v = *new T(); return v; }
int main() {
  printf("%d %d %d %d %g %d %d %ld %d %d %d\n", b1.b, b2.b, b3.b, i1, cd, ci, rr, cl, p1.x, px, pm);
  w = 40; printf("%d %d %d %s %s %s\n", w2, o, ci, s.c_str(), s2.c_str(), s3.c_str()); printf("%d %d %d %d %d\n", e1, e2, e3, e4, e5);
  n::z++; printf("%d %d %d %d\n", n::q.y, n::y, n::yy, o); M::m = 7; M::g++; printf("%d %d %d\n", M::p.y, M::k, o);
  printf("%d ", f(1)); printf("%d\n", f(2)); get<int>() = 5; get<int>()++; printf("%d %d\n", get<int>(), o);
}
