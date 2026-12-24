/* the pragmas that -E keeps, each as clang's printer writes it (1.6.184) */
#pragma once
#pragma push_macro("X")
#pragma pop_macro("X")
#pragma GCC poison zz
#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wunused"
#pragma clang diagnostic pop
#pragma pack(push, 4)
#pragma pack(pop)
#pragma STDC FP_CONTRACT ON
#pragma GCC visibility push(default)
#pragma GCC visibility pop
#pragma mark - x
#pragma region r
#pragma endregion
#pragma omp parallel
#pragma foo bar   baz
#pragma GCC diagnostic warning "-Wall"
#pragma clang loop unroll(full)
#pragma message "m1"
#pragma message("m2")
#pragma GCC warning "w1"
#pragma message "q\"x\\y\ttab"
#pragma message "été"
int x;
#define PUSH _Pragma("clang diagnostic push") int k;
int a; _Pragma("GCC diagnostic push") int b; _Pragma("omp foo") int c;
PUSH
int f(void) { _Pragma("clang diagnostic pop") return 0; }
