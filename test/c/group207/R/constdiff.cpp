// the difference of two places of a const object is an integer (1.6.218)
struct T { int a[4]; int *p, *q; int n; long d() const { return &a[3] - &a[1]; } long e() const { return p - q; } long m() const { return a + 3 - &n; } };
long f(const T &t) { return &t.a[2] - t.a; }
long g(const T *t) { auto d = t->p - t->q; return d + (t->p - 1 - t->q); }
void h(long) {} void h(const int *) = delete;
int main() { T t{}; t.p = t.a + 3; t.q = t.a + 1; h(t.p - t.q); const T u = t; h(u.a - &u.a[1]); return int(t.d() + t.e() + f(t) + g(&t)) - 9; }
