extern "C" int printf(const char *, ...);
struct T { int k; T(int x) : k(x + 1) {} }; struct U { double d; U(double x, int y = 2) : d(x * y) {} };
int x = 3;
const T & r{x}; const T & r2 = x; const T r3{x}; T && r4{x}; const U & u{2.5}; const T & r5(x); const T &r6 = T(x); const T &r7{T{x}}; static const T &r8{x + 1};
namespace n { const T & q{x}; }
int main() { printf("%d %d %d %d %g %d %d %d %d %d\n", r.k, r2.k, r3.k, r4.k, u.d, r5.k, r6.k, r7.k, r8.k, n::q.k); static const T &s{x}; const T &l{x}; printf("%d %d\n", s.k, l.k); }
