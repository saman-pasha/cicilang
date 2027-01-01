extern "C" int printf(const char *, ...);
enum { A = 2, B = 3 }; int f() { enum { A = 7 }; char v[A]; return sizeof v; } char u[A + B]; struct S { char m[A]; int b : B; };
int g(int k) { { enum { A = 9 }; static_assert(A == 9, ""); } static_assert(A == 2, ""); char w[A]; switch (k) { case A: return 20 + sizeof w; case B: return 30; } return 0; } template <int N> struct T { char c[N]; }; T<A> t;
int main() { printf("%d %d %d %d %d %d\n", f(), (int)sizeof u, (int)sizeof(S().m), g(2), g(3), (int)sizeof t); }
