// 1.6.214: unnamed structs, a union and an enumeration that the typedefs of a block and of a lambda name
extern "C" int printf(const char *, ...);
template <class A, class B> constexpr bool same = false; template <class A> constexpr bool same<A, A> = true; template <class T> struct Tr { static int n() { return sizeof(T); } }; template <class T> int k(T t) { return t.a; }
int f(int i) { if (i) { typedef struct { int a; } X; X x{3}; return x.a + Tr<X>::n(); } else { typedef struct { long a, b; } X, *PX; X x{5, 6}; PX p = &x; return p->b + Tr<X>::n() + Tr<PX>::n(); } }
int main() { typedef struct { int a; } X; typedef struct { int a; } Y; typedef Y Z; typedef union { int i; float f; } U; typedef enum { q0, q1, q2 } E; E e = q2; U u; u.i = 4; X x{1}; Y y{2}; const X cx = x; X arr[2] = {{8}, {9}}; for (X &r : arr) r.a++;
  printf("%d %d %d %d %d\n", same<X, Y>, same<Y, Z>, same<X, X>, same<X *, Y *>, same<E, int>); printf("%d %d %d %d %d\n", k(x), k(y), cx.a + arr[1].a, e + u.i, (int) sizeof(E)); printf("%d %d\n", f(1), f(0)); auto l = [](X a) { typedef struct { X in; int z; } W; W w{a, 7}; return w.in.a + w.z; }; printf("%d\n", l(x)); }
