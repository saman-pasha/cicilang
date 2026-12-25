extern "C" int printf(const char *, ...);
struct S { template <class... A> int m(A... a) const { return (sizeof(a) + ... + 0); } template <class... A> static int st(A &&...a) { return (sizeof(a) + ... + 0); } template <class T, class... A> int tm(T t, A... a) { return sizeof(t) * 100 + (sizeof(a) + ... + 0); } };
template <class... A> int fw(A &&...a) { return (sizeof(a) + ... + 0); } template <class... A> int cr(const A &...a) { return (sizeof(a) + ... + 0); } template <class T, class... A> int tf(T t, A... a) { return sizeof(t) * 100 + (sizeof(a) + ... + 0); }
template <class... A> struct Tp { static const int n = sizeof...(A); }; template <class... A> int mk(A... a) { return Tp<A...>::n * 10 + (a + ... + 0); }
template <class T, class... A> T *nw(A &&...a) { return new T(static_cast<A &&>(a)...); } struct Q { long l; char c; Q(long x, char y) : l(x), c(y) {} };
int main() { S s; char ch = 1; printf("%d %d %d %d %d %d\n", s.m<long>(4), s.m<long>(4, ch), s.m<long, char, short>(1, 2, 3), S::st<long>(4), S::st<long>(4L, ch), s.tm<char>(1, 2, ch));
 printf("%d %d %d %d %d %d\n", fw<long>(4), fw<long>(4, ch), cr<double>(1, ch), tf<char, long>(1, 2, ch), mk<long, char>(1, 2), mk<>(1, 2, 3)); Q *q = nw<Q>(3, 'x'); Q *r = nw<Q, long>(4, 'y'); printf("%ld %c %ld %c\n", q->l, q->c, r->l, r->c); delete q; delete r; }
