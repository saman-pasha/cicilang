extern "C" int printf(const char *, ...);
enum class F { a = 3, b };
struct HA { int a[3] = {4, 5, 6}; int (&get())[3] { return a; } int b = 2; int &gb() { return b; } int sum() { return a[0] + b; } };
int main() { HA h; int n = 0; for (int x : HA().get()) n += x; for (int x : h.get()) n += x; printf("%d %d %d\n", n, h.gb(), h.sum()); return 0; }
