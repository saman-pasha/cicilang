// a raw literal operator and a numeric literal operator template over an integer's own spelling -- hexadecimal, octal, binary,
// with digit separators -- and over two spellings of one value on one line, which keep the decimal digits (1.6.100)
#include <cstdio>
int operator""_r(const char *s) { std::printf("%s\n", s); return 0; }
template <char... C> int operator""_t() { char s[] = {C..., 0}; std::printf("%s\n", s); return sizeof...(C); }
unsigned long long operator""_c(unsigned long long v) { return v; }
int main() {
  0x1F_r; 017_r; 0b101_r;
  1'000_r;
  0XaB_r;
  12_r;
  0_r;
  int n = 0x1F_t + 017_t;
  std::printf("%d %llu %llu\n", n, 0x1F_c, 017_c);
  return 0;
}
