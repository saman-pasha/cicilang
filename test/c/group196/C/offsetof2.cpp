/* cicilang 1.6.214: the errors of offsetof in C++, an instance's among them, and -Winvalid-offsetof */
struct S { int a; struct { int x; int v[3]; } in; int f : 3; };
unsigned long f1() { return __builtin_offsetof(S, b); }
unsigned long f2() { return __builtin_offsetof(int, b); }
unsigned long f4() { return __builtin_offsetof(S, a[1]); }
unsigned long f5() { return __builtin_offsetof(S, f); }
unsigned long g1 = __builtin_offsetof(S, zz);
enum { E = __builtin_offsetof(S, zz) };
struct D : S { int e; virtual ~D(); };
unsigned long g2 = __builtin_offsetof(D, a) + __builtin_offsetof(D, e);
struct Fwd; unsigned long g4 = __builtin_offsetof(Fwd, q);
template<class T> unsigned long tf() { return __builtin_offsetof(T, a); }
unsigned long g5 = tf<S>(); struct NoA { int z; }; unsigned long g6 = tf<NoA>();
static_assert(__builtin_offsetof(S, in.v[2]) == 16, "");
