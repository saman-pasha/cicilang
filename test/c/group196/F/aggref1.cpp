#include <cstdio>
struct T { int v; T(int x) : v(x) { std::printf("+%d ", v); } T(const T &o) : v(o.v) { std::printf("c%d ", v); } ~T() { std::printf("-%d ", v); } }; T mk(int k) { return T(k); } struct Q { const T &t; int z; }; struct Q2 { int z; T &&t; const T &u; }; struct QC { const T &t; int g() { return t.v; } }; int cnt() { static int c; return ++c; }
namespace b1 {
int run() { Q q{T(6), cnt()}; std::printf("| %d %d |", q.t.v, q.z); std::printf("\n"); return 0; }
}
namespace b2 {
int run() { Q q = {mk(6), 2}; Q2 r{1, T(3), T(4)}; T w(9); Q s{w, 1}; std::printf("| %d %d %d %d |", q.t.v, r.t.v, r.u.v, s.t.v); std::printf("\n"); return 0; }
}
namespace b3 {
int run() { QC q{T(6)}; std::printf("| %d |", q.g()); { QC r{T(7)}; } std::printf("\n"); return 0; }
}
int main() { b1::run(); b2::run(); b3::run(); return 0; }
