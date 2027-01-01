extern "C" int printf(const char *, ...);
struct D { int k; D(int i = 9) : k(i) { printf("+%d ", k); } D(const D &o) : k(o.k + 100) { printf("c%d ", k); } ~D() { printf("-%d ", k); } }; typedef D D2[2]; using D3 = D[3]; struct H { D d[2]; int z; };
struct Q { int k; ~Q() { printf("~Q%d ", k); } }; typedef Q Q2[2]; typedef Q QQ[2][2]; int sum(const D (&a)[3]) { return a[0].k + a[1].k + a[2].k; } int psum(const D *p, int n) { int s = 0; while (n--) s += p++->k; return s; }
D mk(int i) { return D(i); } D gs[2] = {1, 2}; template <class T, int N> int cnt(T (&&)[N]) { return N; } int thr(int i) { if (i) throw i; return 0; }
int main() {
    printf("%d\n", sum(D3{1, 2})); printf("%d\n", psum(D2{3, 4}, 2)); printf("%d\n", D3{mk(5), D(6), 7}[2].k); { D &&x = D2{8, mk(10)}[1]; printf("x%d ", x.k); } printf("\n");
    { const Q (&q)[2] = Q2{{1}, {2}}; printf("q%d ", q[1].k); } Q2{{3}, {4}}; for (auto &r : QQ{{{1}, {2}}, {{3}, {4}}}) for (auto &c : r) printf("%d ", c.k); printf("\n"); printf("%d\n", cnt(D2{1, 2}));
    try { thr(D2{1, 2}[1].k); } catch (int e) { printf("caught%d ", e); } try { D2{mk(1), thr(3)}; } catch (int e) { printf("caught%d ", e); } printf("\n"); for (int i = 0; i < 2; i++, D2{i}) printf("i%d ", i); while (D2{1, 0}[1].k) ; printf("\n");
    auto &&w = D2{4, 5}; auto &y = gs; const auto &v = D3{}; int z = 1, (&&u)[2] = (int[2]){1, 2}, t = u[1]; printf("%d %d %d %d%d ", w[1].k, y[0].k, v[2].k, z, t); (void)D2{6, 7}; D2{8}, printf("comma "); printf("end\n");
}
void more() { D &&x = D2{8, 3}[1]; const int &k = D2{1, 2}[0].k; const D &y = (D[]){4, 5, 6}[2]; printf("m%d %d %d ", x.k, k, y.k); D z = D2{7, 8}[1]; int &&i = (int[3]){1, 2, 3}[2]; i++; printf("%d %d", i, z.k); } struct Mo { ~Mo() { more(); } } mo;
