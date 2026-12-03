// a literal operator template called by its name with its arguments written, beside its call by a literal (1.6.98)
#include <cstdio>
template <char... C> int operator""_n() { return sizeof...(C); }
template <char... C> int operator""_v() { int v = 0; ((v = v * 10 + (C - '0')), ...); return v; }
int main() {
  std::printf("%d %d\n", operator""_n<(char)49, (char)50, (char)51>(), 1234_n);
  std::printf("%d %d\n", operator""_v<'4', '2'>(), 77_v);
  std::printf("%d\n", operator""_n<>() + operator""_v<(char)57>());
  return 0;
}
