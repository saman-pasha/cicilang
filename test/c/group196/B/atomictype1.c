#include <stdatomic.h>
#include <stdio.h>
int main(void) {
  int i = 0; long l = 1; signed char c = 0; const int ci = 3; int *p = &i; _Atomic short as = 0; atomic_long al = 0; atomic_flag f = ATOMIC_FLAG_INIT;
  printf("%zu %zu %zu\n", sizeof(__atomic_load_n(&c, 5)), sizeof(__atomic_load_n(&p, 5)), sizeof(__atomic_load_n(&ci, 5)));
  printf("%zu %zu %zu\n", sizeof(__atomic_add_fetch(&l, 1, 5)), sizeof(__atomic_exchange_n(&c, 1, 5)), sizeof(__atomic_compare_exchange_n(&l, &l, 1, 0, 5, 5)));
  printf("%zu %zu %zu %zu\n", sizeof(__sync_fetch_and_add(&l, 1)), sizeof(__sync_bool_compare_and_swap(&i, 1, 2)), sizeof(__sync_val_compare_and_swap(&c, 1, 2)), sizeof(__sync_lock_test_and_set(&c, 1)));
  printf("%zu %zu %zu %zu\n", sizeof(atomic_load(&as)), sizeof(atomic_fetch_add(&al, 1)), sizeof(char), sizeof(atomic_exchange(&as, 1)));
  __typeof__(__atomic_load_n(&l, 5)) k = 3; __auto_type a = __atomic_fetch_or(&c, 1, 5);
  printf("%zu %zu %d %d\n", sizeof k, sizeof a, (int)sizeof(__c11_atomic_load(&as, 5)), (int)sizeof(__atomic_load_n(&i, 0)));
  int r = 0 ? __atomic_load_n(&i, 0) : 3L;
  (void)f; return r - 3;
}
