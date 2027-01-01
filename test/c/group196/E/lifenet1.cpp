extern "C" int printf(const char *, ...);
struct M { int id; M(int i) : id(i) { printf("M%d ", i); } M(const M &o) : id(o.id) { printf("C%d ", id); } M(M &&o) : id(o.id) { o.id = 0; printf("V%d ", id); } M &operator=(const M &o) { id = o.id; printf("=%d ", id); return *this; } M &operator=(M &&o) { id = o.id; o.id = 0; printf("v=%d ", id); return *this; } ~M() { printf("~%d ", id); } };
struct Two { M a, b; Two(int x) : a(x), b(a.id + 1) {} }; struct Agg { M m; int k = 4; }; struct Dm { M m{9}; M n = M(8); int z = m.id; };
M make(int i) { M r(i); return r; } M pick(bool b) { M x(1), y(2); return b ? x : y; } M pass(M m) { return m; } void sink(M) {} void look(const M &) {} M &&mv(M &m) { return static_cast<M &&>(m); }
template <class T, class... A> T build(A &&...a) { return T(static_cast<A &&>(a)...); }
struct Ex { M m; Ex(int i) : m(i) {} }; void thrower(int i) { M g(70); if (i) throw Ex(i); } struct Half { M a; Half() : a(5) { throw 1; } ~Half() { printf("never "); } };
int main() {
    { M a = make(1); M b = pass(a); M c = pass(make(3)); a = b; a = make(4); printf("\n"); } printf("\n"); { Two t(5); Two u = t; Agg g{M(6)}; Agg h = g; Dm d; Dm e = static_cast<Dm &&>(d); printf("|%d %d %d ", u.b.id, h.k, e.z); } printf("\n");
    pick(true); printf("\n"); sink(7); look(8); look(make(9)); { M m(3); sink(mv(m)); sink(m); } printf("\n"); auto x = build<Two>(20); printf("\n"); try { thrower(0); thrower(71); } catch (const Ex &e) { printf("[%d] ", e.m.id); } printf("\n"); try { Half h; } catch (int) { printf("half\n"); }
    M *p = new M[2]{M(30), 31}; delete[] p; printf("\n"); M arr[3] = {40, 41, M(42)}; for (M &m : arr) m.id++; printf("\n"); auto l = [m = M(50), &arr] { return m.id + arr[0].id; }; printf("%d\n", l()); { auto l2 = l; printf("%d ", l2()); } printf("\n"); M &&r = make(60); const M &q = r.id > 5 ? make(61) : M(62); printf("%d %d\n", r.id, q.id);
    if (M c = make(63); c.id) printf("if "); switch (M s(64); s.id) { case 64: { M in(65); break; } } printf("\nend\n");
}
