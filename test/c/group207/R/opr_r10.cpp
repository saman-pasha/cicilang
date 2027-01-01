#include <expected>
#include <string>
extern "C" int printf(const char *, ...);
int main() {
  std::expected<int, int> a(3), b(std::unexpect, 4); std::unexpected<int> u(4);
  printf("%d\n", (b == u) + 2 * (a == u) + 4 * (a == 3) + 8 * (b == std::unexpected(5)) + 16 * (a != b) + 32 * (b != u));
  std::expected<int, std::string> r = std::unexpected(std::string("e"));
  printf("%d\n", (r == std::unexpected(std::string("e"))) + 2 * (r == std::unexpected<std::string>("f")) + 4 * (r.error() == "e"));
}
