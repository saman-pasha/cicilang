/* cpubool.c -- clang's CPU builtins are a _Bool (1.6.101): _Generic, sizeof, an int's value of one, a conditional over one, and
   the promotions of one */
#include <stdio.h>
int main(void) {
  __builtin_cpu_init();
  int s = __builtin_cpu_supports("sse2");
  _Bool b = __builtin_cpu_is("intel") || __builtin_cpu_is("amd");
  printf("%d %d %d\n", _Generic(__builtin_cpu_is("intel"), _Bool: 1, int: 2, default: 3), (int)sizeof(__builtin_cpu_supports("avx")),
         __builtin_cpu_supports("sse2") + 1);
  printf("%d %d %d\n", s, b || !b, __builtin_cpu_supports("sse2") ? 7 : 8);
  printf("%d %d %d\n", _Generic(__builtin_cpu_is("amd") + 0, int: 1, default: 2), _Generic(!__builtin_cpu_is("amd"), int: 1, default: 2),
         (int)(__builtin_cpu_supports("avx") * 3L >= 0));
  return 0;
}
