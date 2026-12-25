extern "C" int printf(const char *, ...);
struct T { static constexpr int k = 3; char v; enum { E = 4 }; };
struct S { T *tp; int q[5]; enum { N = sizeof(tp->v), M = sizeof(q) }; static constexpr int z = sizeof(*tp); enum { O = sizeof(tp->k), P = sizeof(tp) }; char a[sizeof(q)]; };
struct U { T t; enum { N = sizeof(t.v) + T::k }; int b : sizeof(t.k); };
struct W { T t; char a[sizeof(t)]; char b[sizeof(t.v) + 1]; };
template <class X> struct Y { X t; X *p; enum { N = sizeof(t.v) + sizeof(p->k) }; };
int main() { printf("%d %d\n", (int) sizeof(W), Y<T>::N); printf("%d %d %d %d %d %d %d %d\n", S::N, S::M, S::z, S::O, S::P, (int) sizeof(S), U::N, (int) sizeof(U)); }
