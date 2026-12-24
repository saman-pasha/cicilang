int g; double d;
auto *q = &g, r = &g;
const int cg = 2;
namespace n { auto a = 1, *p = &d; }
template <class T> T id(T x) { return x; }
int f1() { int k = 1; double e = 2; auto a = k, *p = &e; return a; }
int f2() { auto *p = &g, *r = &cg; return *p; }
int f3() { int k = 1; for (auto i = 0L, *j = &k; i < 1; i++) k += *j; return k; }
int f4() { int k = 1; auto &&f = k, h = 2; return f + h; }
int f5() { int k = 0; double e = 1; auto a = id(k), *p = &e; return a; }
int main() { return *q; }
