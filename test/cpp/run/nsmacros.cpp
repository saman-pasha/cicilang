// a name that only a namespace of the program declares beside the global macros (1.6.73)
#include <cstdio>
namespace app {
  void println(const char *s) { std::printf("[%s]\n", s); }
  const char *format(int k) { return k ? "app" : "zero"; }
  void inner() { std::printf("%s\n", format(1)); println("in"); }   // the namespace's own, in its body
}
void outer() { println("{} {}", 3, "x"); }                          // the global macro, at file scope
int main() { outer(); app::inner(); app::println("x"); std::printf("%s\n", app::format(0)); return 0; }
