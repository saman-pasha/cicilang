extern "C" int printf(const char *, ...);
struct R { int *p; R(int *q) : p(q) { *p += 1; } ~R() { *p *= 2; } };
R get(int *q) { return R(q); }
[[noreturn]] R stop(int k) { throw k; }
int two(int n) { if (n) return 1; stop(5); }
int main() { int x = 1, y = 0; get(&x); x > 5 ? get(&x) : get(&y); get(&x), y++; (void)get(&x); x < 5 ? get(&y) : R(&x); printf("%d %d\n", x, y); try { two(0); } catch (int e) { printf("%d %d\n", e, two(1)); } }
