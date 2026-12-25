extern "C" int printf(const char *, ...);
char d[100]; char a[200];
struct Q { int a[4]; int *d; char pad[sizeof(d)]; char p2[sizeof a]; char p3[sizeof(a) / sizeof(a[0])]; }; template <class T> struct V { T *d; char pad[sizeof(d)]; char q[sizeof(*d)]; }; struct R { short a; struct I { char z[sizeof(a)]; }; enum { E = sizeof(a) }; static constexpr int k = sizeof(a); };
int main() { long double d = 1, a = 2; V<int> v; V<short> w; printf("%zu %zu %zu %zu %zu %zu %zu\n", sizeof(Q::pad), sizeof(Q::p2), sizeof(Q::p3), sizeof v.pad, sizeof v.q, sizeof w.q, sizeof(R::I)); printf("%d %d %g\n", (int)R::E, R::k, (double)(d + a)); }
