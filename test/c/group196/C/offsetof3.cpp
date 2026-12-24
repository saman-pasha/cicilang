/* cicilang 1.6.214: offsetof of a base's, an anonymous union's and an element's member */
extern "C" int printf(const char *, ...);
#define OFF(t, m) __builtin_offsetof(t, m)
struct S { int a; union { int u; struct { char c; double d; }; }; int v[4]; }; struct D : S { int e; }; struct E : D { char z; struct { int q; } in[3]; };
template<class T> struct W { T t; char c; T u; };
int main() { printf("%d %d %d %d %d %d %d %d %d %d\n", (int)OFF(S, u), (int)OFF(S, d), (int)OFF(S, v[2]), (int)OFF(D, e), (int)OFF(D, a), (int)OFF(E, d), (int)OFF(E, z), (int)OFF(E, in[1].q), (int)OFF(W<double>, u), (int)OFF(W<S>, c)); int n = 3; return (int)OFF(S, v[0]) + n * 0; }
static_assert(OFF(D, v[1]) == 28, "");
