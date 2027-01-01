// calls that no overload is the best for: a nearer base at one argument and a better conversion at another, two bases of which neither is the other's
struct in_t {}; struct fw_t : in_t {}; struct ra_t : fw_t {}; struct oth { int o; }; struct both : fw_t, oth {}; struct P0 { int p; }; struct P1 : P0 { int q; }; struct P2 : P1 { int r; };
int adv(in_t, int) { return 1; }
int adv(fw_t, long) { return 2; }
struct S { int m(in_t, int) { return 1; } int m(fw_t, long) { return 2; } S() {} S(in_t, int) {} S(fw_t, long) {} };
int f(ra_t r) { return adv(r, 1); }
int g(ra_t r) { S s; return s.m(r, 1); }
int h(ra_t r) { S s(r, 1); return 0; }
int adp(P0 *, int) { return 1; }
int adp(P1 *, long) { return 2; }
int adr(const P0 &, int) { return 1; }
int adr(const P1 &, long) { return 2; }
int i(P2 *r) { return adp(r, 1); }
int j(P2 &r) { return adr(r, 1); }
int k(P2 &r) { return adr(r, 1L) + adr(r, 'c') + adp(&r, 1L); }
int two(P0, P1) { return 1; }
int two(P1, P0) { return 2; }
int l(P2 r) { return two(r, r); }
int un(fw_t) { return 1; }
int un(oth) { return 2; }
int m(both b) { return un(b); }
int vp(void *, int) { return 1; }
int vp(P0 *, long) { return 2; }
int n(P2 *r) { return vp(r, 1); }
int cv(P0, long) { return 1; }
int cv(const P0 &, unsigned long) { return 2; }
int o(P2 r) { return cv(r, 1); }
struct V { V(P2) {} };
int uv(V, int) { return 1; }
int uv(P1, long) { return 2; }
int p(P2 r) { return uv(r, 1); }
int uw(P1, long) { return 1; }
int uw(V, int) { return 2; }
int q(P2 r) { return uw(r, 1); }
int uz(V, int, int, int) { return 1; }
int uz(P1, long, long, long) { return 2; }
int t(P2 r) { return uz(r, 1, 1, 1); }
int main() { return 0; }
