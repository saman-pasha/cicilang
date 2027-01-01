/* cicilang 1.6.214: the arguments of clang's builtins: constants in their range, powers of 2, probabilities, a vector's indexes, memory orders and an atomic operation's place */
#include <stdio.h>
typedef int v4 __attribute__((vector_size(16)));
int k; void *vp;
void f1(void *p) { __builtin_prefetch(p, 2); }
void f2(void *p) { __builtin_prefetch(p, 1, 4); }
void f3(void *p) { __builtin_prefetch(p, k); }
void *f4(void *p) { return __builtin_assume_aligned(p, 3); }
void *f5(void *p) { return __builtin_assume_aligned(p, k); }
unsigned long f6(void *p) { return __builtin_object_size(p, 4); }
unsigned long f7(void *p) { return __builtin_object_size(p, k); }
void *f8(void) { return __builtin_frame_address(-1); }
void *f9(void) { return __builtin_return_address(k); }
_Bool f10(void *p) { return __builtin_is_aligned(p, 3); }
void *f11(void *p) { return __builtin_align_up(p, 12); }
int f12(int x) { return __builtin_align_down(x, 0); }
int f13(int x) { return __builtin_expect_with_probability(x, 1, 1.5); }
int f16(double d) { return __builtin_isfpclass(d, 2048); }
v4 f17(v4 a, v4 b) { return __builtin_shufflevector(a, b, 0, 1, 2, 9); }
int f18(int *p) { return __atomic_load_n(p, 9); }
void f19(int *p) { __atomic_store_n(p, 1, __ATOMIC_ACQUIRE); }
int f20(int *p) { return __atomic_load_n(p, __ATOMIC_RELEASE); }
int f21(int *p, int *e) { return __atomic_compare_exchange_n(p, e, 1, 0, __ATOMIC_ACQUIRE, __ATOMIC_RELEASE); }
int f22(float *p) { return __atomic_fetch_add(p, 1, 0); }
int f23(const int *p) { return __atomic_exchange_n(p, 1, 0); }
