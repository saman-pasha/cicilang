/* GCC'S LEGACY __sync BUILTINS, clang's __builtin_assume, GCC's #pragma weak, and C23's forms that clang reads at every level
   of C (1.6.84): an enum's fixed type, [[...]] after a declarator's name, on a declaration and on a statement, and GNU's
   __typeof_unqual__ -- each a syntax error or `call to undeclared function' under -std=c17 before */
#include <stdio.h>

#ifdef __ELF__   /* an undefined weak function: ELF's linker gives it the address 0; Mach-O's refuses the link (1.6.166) */
#pragma weak weak_fn
int weak_fn(void);
#define WEAK_FN_ABSENT (weak_fn == 0)
#else
#define WEAK_FN_ABSENT 1
#endif
int weak_def(void);
#pragma weak weak_def
int weak_def(void) { return 7; }

enum Big : long { SMALL = 1, LARGE = 5000000000 };
enum Byte : unsigned char { B0, B1 = 200 };

static int calls;
static int effect(void) { return ++calls; }

[[nodiscard]] static int pick(int c) {
  int y [[maybe_unused]] = 2;
  switch (c) {
  case 1: y++; [[fallthrough]];
  case 2: return y;
  }
  return 0;
}

int main(void) {
  int a = 3; long l = 10; unsigned char u = 0xF0;
  int f1 = __sync_fetch_and_add(&a, 2), f2 = __sync_add_and_fetch(&a, 1);
  long f3 = __sync_fetch_and_sub(&l, 4), f4 = __sync_sub_and_fetch(&l, 1);
  unsigned char f5 = __sync_fetch_and_or(&u, 0x0F), f6 = __sync_and_and_fetch(&u, 0x3C), f7 = __sync_xor_and_fetch(&u, 0xFF);
  printf("%d %d %d %ld %ld %ld %d %d %d\n", f1, f2, a, f3, f4, l, f5, f6, f7);
  int old = __sync_val_compare_and_swap(&a, 6, 9), miss = __sync_bool_compare_and_swap(&a, 6, 1), hit = __sync_bool_compare_and_swap(&a, 9, 4);
  int prev = __sync_lock_test_and_set(&a, 11), mid = a; __sync_synchronize(); __sync_lock_release(&a);
  printf("%d %d %d %d %d %d %zu\n", old, miss, hit, prev, mid, a, sizeof(__sync_bool_compare_and_swap(&a, 0, 0)));
  int x = 5; __builtin_assume(x > 0); __builtin_assume(effect() > 0);
  printf("%d %d\n", x, calls);
  printf("%d %d\n", WEAK_FN_ABSENT, weak_def());
  printf("%zu %zu %zu %zu %zu %d\n", sizeof(enum Big), sizeof(SMALL), sizeof(LARGE), sizeof(enum Byte), sizeof(B1), B1 + 100);
  const volatile int cv = 4; __typeof_unqual__(cv) m = cv; m++; __typeof_unqual(cv) n = m * 2;
  printf("%d %d %d %d\n", m, n, pick(1), pick(2));
  return 0;
}
