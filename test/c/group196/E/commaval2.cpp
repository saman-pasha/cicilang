extern "C" int printf(const char *, ...);
struct T { int v; T(int x) : v(x) {} T(const T &o) : v(o.v) { printf("c%d ", v); } ~T() { printf("~%d ", v); } int get() const { return v; } };
T g(int k) { return T(k); } void nop() {} int f(const T &t) { return t.v; } int h(T t) { return t.v; } T ret(int k) { return (nop(), g(k)); }
int main() { int x = 1; { T t = g(14); t = x ? g(21) : g(22); printf("%d ", t.v); } printf("|14\n"); { T t = g(14); f(x ? g(1) : g(2)); h(x ? g(1) : g(2)); printf("%d ", t.v); }  printf("|15\n"); { T t = g(14); t = x ? T(1) : g(2); t = x ? t : g(3); h(x ? t : g(4)); } printf("|16\n"); try { throw x ? g(5) : g(6); } catch (T &e) { printf("%d ", e.v); } printf("|17\n"); delete new T(x ? g(7) : g(8)); printf("|18\n");
 T a[2] = {(nop(), g(1)), x ? g(2) : g(3)}; struct P { T t; int k; } p = {(nop(), g(4)), 1}; printf("|19\n"); return 0; }
