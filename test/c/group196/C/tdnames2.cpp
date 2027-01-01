// 1.6.214: two structs of no name are two types, in a specialization, an overload set, a member, a template and an operator
extern "C" int printf(const char *, ...);
typedef struct { int a, b; } P2; typedef struct { int a, b; } Q2; typedef union { int i; float f; } U2; typedef enum { ea, eb } E1; typedef enum { ec, ed } E2; typedef P2 *PP; typedef struct { P2 p; Q2 q[2]; } Out; typedef P2 Arr[3];
template <class T> int id() { static int n; return ++n; } template <class T> int kind(T) { return 0; } template <> int kind<P2>(P2 p) { return 10 + p.a; } template <> int kind<Q2>(Q2 q) { return 20 + q.b; } template <> int kind(E1) { return 30; } template <> int kind(E2) { return 40; }
template <class T> struct H { static const int v = 0; }; template <class T> struct H<T *> { static const int v = 1 + H<T>::v; }; template <> struct H<P2> { static const int v = 100; }; template <> struct H<Q2> { static const int v = 200; }; template <class A, class B> struct H<A (*)(B)> { static const int v = H<A>::v + H<B>::v; };
template <class T, class... R> struct Ix; template <class T, class... R> struct Ix<T, T, R...> { static const int v = 0; }; template <class T, class F, class... R> struct Ix<T, F, R...> { static const int v = 1 + Ix<T, R...>::v; };
template <class T> auto twice(T a, T b) { return a.a + b.b; } template <class A, class B> int mix(A, B) { return 1; } template <class A> int mix(A, A) { return 2; }
template <class T> concept IsP = requires(T t) { t.a; t.b; } && H<T>::v == 100; template <IsP T> int con(T) { return 1; } template <class T> int con(T) { return 2; }
P2 mkp(Q2 q) { return {q.a, q.b}; }
int main() { P2 p{1, 2}; Q2 q{3, 4}; U2 u; u.i = 1; Out o{{5, 6}, {{7, 8}, {9, 10}}}; id<P2>(); id<P2>(); Arr ar = {{1, 2}, {3, 4}, {5, 6}};
  printf("%d %d %d\n", id<P2>(), id<Q2>(), id<U2>()); printf("%d %d %d %d %d %d\n", kind(p), kind(q), kind(ea), kind(ec), kind(u), kind(o.q[1]));
  printf("%d %d %d %d %d\n", H<P2>::v, H<Q2>::v, H<PP>::v, H<Q2 *>::v, H<decltype(&mkp)>::v); printf("%d %d %d\n", Ix<Q2, P2, Q2>::v, Ix<E2, E1, U2, E2>::v, Ix<P2, Q2, E1, P2>::v);
  printf("%d %d %d %d %d\n", twice(p, p), mix(p, q), mix(p, p), con(p), con(q)); auto [x, y] = p; auto l = [](P2 z) { return z.a; }; printf("%d %d %d %d\n", x, y, l(ar[2]), mkp(o.q[0]).b); }
