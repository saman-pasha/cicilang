// the program's own function beside the library's of the same name and parameters, which only std's qualifier names (1.6.218)
#include <exception>
#include <type_traits>
#include <utility>
#include <cstdio>
constexpr bool is_constant_evaluated() { return true; }
int uncaught_exceptions() { return 7; }
bool uncaught_exception_(int k) { return k; }
void terminate() { std::puts("mine"); }
namespace n { int uncaught_exceptions() { return 9; } int g() { return uncaught_exceptions() + std::uncaught_exceptions() + ::uncaught_exceptions(); } }
struct S { int uncaught_exceptions() { return 5; } int h() { return uncaught_exceptions() + std::uncaught_exceptions(); } };
int main() {
  terminate(); std::terminate_handler th = std::get_terminate(); (void)th;
  bool a = std::is_constant_evaluated(), b = is_constant_evaluated();
  std::printf("%d %d\n", a, b);
  std::printf("%d %d %d %d\n", uncaught_exceptions(), std::uncaught_exceptions(), n::g(), S().h());
  int (*p)() = uncaught_exceptions; int (*q)() = std::uncaught_exceptions; std::printf("%d %d\n", p(), q());
}
