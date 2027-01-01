#include <cstddef>
#include <ios>
#include <cstdio>
#include <chrono>
#include <charconv>
enum class byte { a = 1, b = 2, c = 3 }; byte operator|(byte x, byte y) { return byte(int(x) | int(y)); } byte &operator|=(byte &x, byte y) { return x = x | y; } enum errc { e1, e2 }; int operator&(errc a, std::byte b) { return 77; }
namespace n { enum class byte : unsigned char { z = 9 }; int operator^(byte a, std::byte b) { return int(a) * 10 + int(b); } }
int main() {
  std::byte s{3}; s |= std::byte{4}; s <<= 1; s &= std::byte{0xf}; s ^= std::byte{1}; s >>= 1; printf("%d %d %d\n", std::to_integer<int>(s), (int)(s | std::byte{8}), (int)(~s & std::byte{15}));
  ::byte m = ::byte::a; m |= ::byte::b; printf("%d %d %d\n", (int)m, (int)(::byte::a | ::byte::c), e2 & s); printf("%d\n", n::byte::z ^ std::byte{5}); std::chars_format f = std::chars_format::hex; f |= std::chars_format::fixed; f = f & ~std::chars_format::hex; printf("%d %d\n", (int)f == (int)std::chars_format::fixed, s == std::byte{2});
  std::ios_base::fmtflags g = std::ios_base::hex; g |= std::ios_base::showbase; printf("%d %d\n", (g & std::ios_base::hex) != 0, e1 == e2); return 0; }
