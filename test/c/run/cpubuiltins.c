/* cpubuiltins.c -- clang's CPU builtins on x86-64 (1.6.96): __builtin_cpu_init, __builtin_cpu_supports of a feature of each word
   and of a level, and __builtin_cpu_is of a vendor, a type and a subtype, over libgcc's tables; what every x86-64 machine
   answers alike is printed, and the rest is held to what the features imply of one another */
#include <stdio.h>
int main(void) {
  __builtin_cpu_init();
  int vendors = __builtin_cpu_is("intel") + __builtin_cpu_is("amd");
  printf("%d %d %d %d %d %d\n", __builtin_cpu_supports("cmov"), __builtin_cpu_supports("sse2"), __builtin_cpu_supports("x86-64"),
         __builtin_cpu_supports("nosuch"), __builtin_cpu_supports("avx2+bmi2"), vendors <= 1);
  printf("%d %d %d %d\n", __builtin_cpu_supports("avx2") <= __builtin_cpu_supports("avx"), __builtin_cpu_supports("sse4.2") <= __builtin_cpu_supports("sse4.1"),
         __builtin_cpu_supports("x86-64-v2") <= __builtin_cpu_supports("sse4.2"), __builtin_cpu_supports("avx512vl") <= __builtin_cpu_supports("avx512f"));
  int t = __builtin_cpu_is("haswell") + __builtin_cpu_is("znver3") + __builtin_cpu_is("corei7") + __builtin_cpu_supports("gfni") + __builtin_cpu_supports("x86-64-v3");
  printf("%d\n", t >= 0 && t <= 5);
  return 0;
}
