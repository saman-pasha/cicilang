// literal operators (1.6.88): a raw operator over a literal's text and a numeric literal operator template over its
// characters, where the suffix has no cooked operator, beside clang++'s outputs
#include <cstdio>
template <char... Cs> int operator""_t() { return sizeof...(Cs); }
int operator""_r(const char *s) { int n = 0; while (*s) { n = n * 10 + (*s - '0'); s++; } return n; }
int operator""_f(const char *s) { int n = 0; while (*s) { n++; s++; } return n; }
template <char... Cs> constexpr int digits() { return sizeof...(Cs); }
template <char... Cs> int operator""_d() { return digits<Cs...>() * 10; }
unsigned long long operator""_c(unsigned long long v) { return v * 2; }
int operator""_c(const char *s) { return -1; }
int main() {
  std::printf("%d %d %d %d %d\n", 123_t, 4567_t, 42_r, 1.25_f, 99_d);
  std::printf("%llu\n", 21_c);
  return 0;
}
