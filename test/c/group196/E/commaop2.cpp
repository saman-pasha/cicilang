extern "C" int printf(const char *, ...);
enum E { e1 = 1, e2 = 2 }; int operator,(E a, E b) { return a * 100 + b; } enum class F { a = 3 }; F operator,(F f, int k) { printf("F%d ", k); return f; }
struct V { int k; }; template <class T> V operator,(V a, const T &t) { return V{a.k + int(t)}; } struct Pl { int k; }; void nothing() {}
template <class... A> int last(A... a) { return (a, ...); }
int main() { Pl p{4}; V v{1}; int x = (p, 3); int y = (nothing(), p).k; int z = (p, nothing(), 6); int q = (5, p).k; printf("%d %d %d %d\n", x, y, z, q); printf("%d %d %d\n", (e1, e2), last(e1, e2), (e1, 7)); F f = (F::a, 9, 10); printf("%d %d\n", (int)f, (v, 5, 6L).k); (nothing(), nothing()); (v, nothing()); v, nothing(), nothing(); }
