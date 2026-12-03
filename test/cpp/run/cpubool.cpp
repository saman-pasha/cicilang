// clang's CPU builtins are a bool in C++ (1.6.101): sizeof, an overload of bool beside one of int, and a value in a condition
#include <cstdio>
int f(bool) { return 1; }
int f(int) { return 2; }
int main() {
  __builtin_cpu_init();
  std::printf("%d %d %d\n", (int)sizeof(__builtin_cpu_supports("sse2")), f(__builtin_cpu_is("intel")), __builtin_cpu_supports("sse2") ? 7 : 8);
  return 0;
}
