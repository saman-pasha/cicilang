#ifndef CCL
#define own
#endif
extern "C" int printf(const char *, ...) noexcept;
int live = 0;
struct I { int v; I(int v) noexcept : v(v) { ++live; } ~I() { --live; } };
struct A { own I *b[3]; int n; A() noexcept : n(0) { for (int i = 0; i < 3; i++) b[i] = nullptr; } ~A() { for (int i = 0; i < 3; i++) delete b[i]; } void put(int i, int v) noexcept { delete b[i]; b[i] = new I(v); ++n; } int at(int i) const noexcept { return b[i] ? b[i]->v : -1; } };
template <class T, int N> struct V { own T *b[N]; V() noexcept { for (int i = 0; i < N; i++) b[i] = nullptr; } ~V() { for (int i = 0; i < N; i++) delete b[i]; } T &at(int i) noexcept { if (!b[i]) b[i] = new T(i * 10); return *b[i]; } };
void drop(own A *a) noexcept { delete a; }
int main() {
  own A *a = new A(); a->put(0, 4); a->put(2, 5); a->put(2, 6); printf("%d %d %d %d %d\n", a->at(0), a->at(1), a->at(2), a->n, live); delete a; printf("%d\n", live);
  own A *c = new A(); c->put(1, 9); drop(c); printf("%d\n", live);
  own V<I, 4> *v = new V<I, 4>(); int s = v->at(1).v + v->at(3).v; printf("%d %d\n", s, live); delete v; printf("%d\n", live);
  own A *k = new A[2]; k[0].put(1, 3); k[1].put(2, 8); printf("%d %d\n", k[0].at(1) + k[1].at(2), live); delete[] k; printf("%d\n", live);
  return 0;
}
