#pragma foo bar
#pragma GCC optimize ("O2")
#pragma GCC diagnostic push
#pragma GCC diagnostic ignored "-Wunknown-pragmas"
#pragma ivdep
#pragma GCC diagnostic pop
#pragma omp parallel
#pragma region x
_Pragma("GCC target(\"avx\")") int a;
_Pragma("weak a") _Pragma("once_more")
#define P _Pragma("pp1")
P int b;
#pragma clang loop_x
#pragma STDC FOO
#pragma
int main(void) {
#pragma novector
  for (int i = 0; i < 3; i++) a++;
  return 0; }
#include "wprag1.h"
