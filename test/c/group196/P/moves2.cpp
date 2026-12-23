// ... C++'s: a base's part beside a derived class's tail, a virtual class, captures, arrays, a throw's object, a reference to a temporary, a structured binding
#include <cstdio>
#include <cstring>
#include <array>
#include <vector>
#include <algorithm>
#include <string>
#include <optional>
struct Pod { int id; char name[60]; double d[6]; };
struct Base { virtual int f() const { return a; } int a = 1; char pad[31] = "base"; long l = 9; };
struct Der : Base { char tail = 't'; int f() const override { return a + tail; } char more[40] = "der"; };
class C { public: C(int i) : id(i) { for (int k = 0; k < 20; k++) v[k] = i * k; } int sum() const { int s = 0; for (int x : v) s += x; return s + id; } private: int id; int v[20]; };
struct Np { Np() : x(3) { std::memset(c, 'n', sizeof c); } int x; char c[33]; };
struct Npd : Np { char t = 'T'; };
union U { char c[70]; long l[3]; };
struct M { M(int i) : s(std::to_string(i) + " is long enough to be on the heap"), p{ i, "m", { 1, 2 } } {} std::string s; Pod p; std::array<int, 30> arr{}; };
struct Bf { unsigned a : 3; unsigned b : 13; long c[5]; };
struct alignas(64) Al { char c[70] = "al"; int n = 0; };
static Al mkal(int i) { Al a; a.n = i; return a; }
static long low(const Al &a) { return reinterpret_cast<unsigned long>(&a) & 63; }
static int byval(int, Al a) { return low(a) ? -1 : a.n; }
static Pod mk(int i) { Pod p = {}; p.id = i; std::snprintf(p.name, sizeof p.name, "p%d", i); return p; }
static Pod copy(const Pod &p) { return p; }
static int val(Pod p) { p.id++; return p.id + p.name[1]; }
static Pod &ref(Pod &p) { return p; }
template <class T> void sw(T &a, T &b) { T t = a; a = b; b = t; }
static Pod thrower(int c, const Pod &x) { return c ? throw x : x; }
int main() {
    Pod a = mk(1), b(a), c(mk(2)); const Pod &r = mk(3); Pod d = r; Pod *q = new Pod(d), *w = new Pod(c); Pod e = true ? a : c; (a = b) = c; ref(b) = *q; sw(a, b);
    std::printf("%d %d %d %d %d %d %d %d\n", a.id, b.id, c.id, d.id, e.id, r.id, val(*w), val(copy(*q)));
    Der x, y; x.a = 5; y.tail = 'y'; static_cast<Base &>(y) = x; Base z = y; Der g = y; std::printf("%d %d %d %c %s %s\n", y.f(), z.f(), g.f(), y.tail, y.more, z.pad);
    Npd n1, n2; n1.t = 'A'; n2.t = 'B'; n2.x = 8; static_cast<Np &>(n1) = n2; std::printf("%c %d\n", n1.t, n1.x);
    C k(3), l(4), m = k; k = l; std::printf("%d %d %d\n", k.sum(), l.sum(), m.sum());
    std::array<Pod, 3> arr{ mk(9), mk(7), mk(8) }; auto arr2 = arr; std::sort(arr.begin(), arr.end(), [](const Pod &a, const Pod &b) { return a.id < b.id; }); std::printf("%d %d %d %d\n", arr[0].id, arr[1].id, arr[2].id, arr2[0].id);
    std::vector<Pod> v; for (int i = 0; i < 20; i++) v.push_back(mk(i * 7 % 20)); std::sort(v.begin(), v.end(), [](Pod a, Pod b) { return a.id < b.id; }); v.insert(v.begin() + 3, a); v.erase(v.begin()); int s = 0; for (auto p : v) s = s * 3 + p.id; std::printf("%d\n", s);
    M m1(4), m2 = m1; m2.arr[3] = 5; m1 = m2; M m3 = std::move(m2); std::printf("%s %s %d %d\n", m1.s.c_str(), m3.p.name, m1.arr[3], m3.arr[29]);
    U u{ "union" }, u2 = u; u = u2; std::printf("%s\n", u.c); Bf f1{ 5, 1000, { 1, 2, 3, 4, 5 } }, f2 = f1; f2.a = 2; f1 = f2; std::printf("%u %u %ld\n", +f1.a, +f1.b, f1.c[4]);
    auto lam = [a, u](int i) mutable { a.id += i; return a; }; Pod o = lam(2); auto lam2 = lam; std::printf("%d %d\n", o.id, lam2(1).id);
    std::optional<Pod> opt; opt = mk(12); auto opt2 = opt; std::printf("%d\n", opt2->id); try { thrower(1, a); } catch (Pod pc) { std::printf("caught %d\n", pc.id); } std::printf("%d\n", thrower(0, a).id);
    volatile Bf vb = { 1, 2, { 3 } }; std::printf("%ld\n", vb.c[0]); auto [i1, n, dd] = a; std::printf("%d %s\n", i1, n);
    const Al &ra = mkal(3); const Al la = mkal(4); std::printf("%ld %ld %d %d\n", low(ra), low(mkal(5)), byval(1, la), byval(1, mkal(6)));
    delete q; delete w; return 0;
}
