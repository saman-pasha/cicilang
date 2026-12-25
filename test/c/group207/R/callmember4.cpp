// A REFERENCE BOUND TO A CALL IN A CLASS'S SCOPE is judged by the class's own function, not by the file's of its name ([basic.lookup.unqual]/8).
extern "C" int printf(const char *, ...);
namespace g1 {
int f() { return 3; }
struct M { static int k; static int &f() { return k; } static int &g; static int &h; static int &e(int) { return k; } static int e(double) { return 1; } }; int M::k = 9; int &M::g = f(); int &M::h = e(1);
int run() { M::g = 4; return M::k + M::h; }
}
namespace g2 {
int f() { return 3; } int &h(); int gv = 2; int &h() { return gv; }
struct B { int z = 5; int &f() { return z; } };
struct M : B { static int k; int m = 1; static int &s() { return k; } int h() { return 1; } int &t() { return m; }
  int a() { int &r = f(); r += 1; int &q = s(); q += 1; int &w = t(); w += 1; int &&e = h(); int &g = g2::h(); g += 1; return z * 1000 + k * 100 + m * 10 + e + gv; } int &n = t(); };
int M::k = 1;
int run() { M m; m.n = 4; return m.a() - 6000; }
}
int main() { printf("%d %d\n", g1::run(), g2::run()); return 0; }
