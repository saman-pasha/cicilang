extern "C" int printf(const char *, ...);
struct X { int k; X(int k) : k(k) {} X(const X &o) : k(o.k + 100) { printf("c%d ", k); } X &operator=(const X &o) { k = o.k + 1000; return *this; } ~X() { printf("~%d ", k); } int g() const { return k; } X np() const { return X(k + 2); } int operator+(int i) const { return k + i; } };
struct V { int k; V(int k) : k(k) {} V(const V &o) : k(o.k + 1) {} };
#define MAX(a, b) ({ __typeof__(a) a_ = (a); __typeof__(b) b_ = (b); a_ > b_ ? a_ : b_; })
#define SQ(e) ({ auto t_ = (e); t_ * t_; })
int f(int n) { if (({ X(n).g(); }) > 3) return 1; while (({ X(n).g() < 3; })) n++; for (int i = 0; ({ X(i).g(); }) < 2; i++) printf("i%d ", i); switch (({ X(n).g(); })) { case 3: printf("three "); } return ({ int r = n; r += X(1).g(); r; }); }
void eat(X x) { printf("e%d ", x.k); } void see(const X &x) { printf("s%d ", x.k); }
template <class T> T tw(T x) { return ({ T y = x; y; }); }
int main() { X b(5); printf("%d\n", f(1)); printf("%d\n", f(9)); eat(({ X(4); })); printf("\n"); see(({ X(4); })); printf("\n"); eat(({ b; })); printf("\n"); see(({ b.np(); })); printf("\n"); b = ({ X(6); }); printf("%d\n", b.k);
  X a[2] = { ({ X(1); }), ({ b.np(); }) }; printf("%d %d\n", a[0].k, a[1].k); X *p = new X(({ X(2); })); printf("%d\n", p->k); delete p; printf("\n"); const X &r = ({ X(3); }); printf("%d\n", r.k); printf("%d\n", ({ X(3); }) + 4); int q = 0; auto l = [&] { return ({ X(7).g() + q; }); }; printf("%d\n", l());
  V v(1); V w = ({ v; }); printf("%d %d\n", w.k, ({ V(4); }).k); printf("%d %d\n", MAX(3, X(8).g()), SQ(X(3).g())); X t = tw(X(20)); printf("%d\n", t.k); int &z = b.k; ({ z; }) + 1; z = ({ int u = X(2).g(); u; }) + ({ X(3).g(); }); printf("%d\n", b.k); return b.k; }
