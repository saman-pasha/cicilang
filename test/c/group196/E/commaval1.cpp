extern "C" int printf(const char *, ...);
struct T { int v; T(int x) : v(x) {} T(const T &o) : v(o.v) { printf("c%d ", v); } ~T() { printf("~%d ", v); } int get() const { return v; } };
T g(int k) { return T(k); } void nop() {} int f(const T &t) { return t.v; } int h(T t) { return t.v; } T ret(int k) { return (nop(), g(k)); }
int main() { 
 f((nop(), g(1))); printf("|1\n"); h((nop(), g(2))); printf("|2\n"); { const T &r = (nop(), g(3)); printf("%d ", r.v); } printf("|3\n"); { T u((nop(), g(4))); printf("%d ", u.v); } printf("|4\n"); int x = (nop(), g(5)).v; printf("%d |5\n", x); x = (nop(), g(6)).get(); printf("%d |6\n", x);
 { T w = ret(7); printf("%d ", w.v); } printf("|7\n"); (nop(), g(8)); printf("|8\n"); (void)(nop(), g(9)); printf("|9\n"); { T c = x ? (nop(), g(10)) : g(11); printf("%d ", c.v); } printf("|10\n"); try { throw (nop(), g(12)); } catch (T &e) { printf("%d ", e.v); } printf("|12\n"); { T *p = new T((nop(), g(13))); delete p; } printf("|13\n");
 { T t = g(14); t = (nop(), g(15)); printf("%d ", t.v); t = ((nop(), nop()), g(16)); t = (g(17), (nop(), g(18))); printf("%d ", t.v); T *q = &t; *q = (nop(), T(19)); (t = (nop(), g(20))).v++; printf("%d ", t.v); t = x ? (nop(), g(21)) : g(22); printf("%d ", t.v); } printf("|14\n"); return 0; }
