// a constexpr evaluation that meets an undefined step in a function that it calls, with the notes of the calls (1.6.196; [expr.const]/5.8)
constexpr int f(int x) { return x + 1; }
constexpr int g(int x) {
  int s = 0;
  for (int i = 0; i < 4; i++)
    s = s * x + i;
  return s;
}
constexpr int h(int x) { return g(x) + f(x); }
constexpr unsigned hash(const char *s) { unsigned r = 2166136261u; while (*s) { r ^= (unsigned char)*s++; r *= 16777619u; } return r; }
constexpr unsigned long long h64(const char *s) { unsigned long long r = 14695981039346656037ull; while (*s) { r ^= (unsigned char)*s++; r *= 1099511628211ull; } return r; }
constexpr unsigned char uc(unsigned char c) { return c * 200 + 100; }
constexpr int dv(int a, int b) { return a / b; }
constexpr int ok1 = f(5), ok2 = g(10), ok3 = h(7);
constexpr unsigned hh = hash("hello world"); constexpr unsigned long long hl = h64("hello world"); constexpr unsigned char u2 = uc(250);
#ifdef BAD
constexpr int a = f(2147483647);
constexpr int b = g(2000000);
constexpr int c = h(2147483647);
int main() {
  constexpr int d = f(2147483647);
  const int e = f(2147483647);
  return 0;
}
#else
extern "C" int printf(const char *, ...);
int main() { constexpr int d = f(7); constexpr unsigned k = hash("xyz"); static_assert(hash("a") != 0); printf("%d %d %d %u %llu %d %d %u\n", ok1, ok2, ok3, hh, hl, u2, d, k); }
#endif
