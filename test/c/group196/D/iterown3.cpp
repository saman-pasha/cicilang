extern "C" int printf(const char *, ...);
struct It { int *p; int n; }; struct V { const int *b; int len; const int *begin() const { return b; } const int *end() const { return b + len; } };
struct A { int e[3]; It at(int i) { return {e + i, i}; } V all() const { return V{e, 3}; } static V lit() { static const int k[] = {7, 8}; return {k, 2}; } };
struct M { A a[2]; It f(int i) { return a[i].at(1); } V g(int i) const { return a[i].all(); } };
int main() { A a{{1, 2, 3}}; It i = a.at(1); *i.p = 9; int t = 0; for (int x : a.all()) t += x; for (int x : A::lit()) t += x; M m{{{{1, 2, 3}}, {{4, 5, 6}}}}; It j = m.f(1); *j.p += 100; for (int x : m.g(1)) t += x; printf("%d %d\n", t, *m.f(1).p); }
