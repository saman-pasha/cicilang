/* the types of the atomic built-ins' values, asked by _Generic (1.6.218) */
#include <stdio.h>
#define T(e) _Generic((e), int: 'i', unsigned: 'u', long: 'l', unsigned long: 'U', signed char: 'c', short: 's', _Bool: 'b', long long: 'L', int *: 'p', default: '?')
static unsigned long ul = 1; static signed char c = -3; static short s = 4; static int *p; static long long ll; static _Atomic(short) as; static unsigned u; static volatile long vl;
int main(void) {
  printf("%c%c%c%c", T(__atomic_fetch_add(&ul, 1, 0)), T(__atomic_fetch_max(&c, 1, 0)), T(__atomic_load_n(&s, 0)), T(__atomic_exchange_n(&p, 0, 0)));
  printf("%c%c%c%c", T(__atomic_sub_fetch(&ll, 1, 0)), T(__sync_fetch_and_add(&u, 1)), T(__sync_val_compare_and_swap(&c, 1, 2)), T(__sync_bool_compare_and_swap(&c, 1, 2)));
  printf("%c%c%c%c", T(__c11_atomic_load(&as, 0)), T(__c11_atomic_fetch_add(&as, 1, 0)), T(__c11_atomic_exchange(&as, 1, 0)), T(__atomic_nand_fetch(&vl, 1, 0)));
  printf("%c%c\n", T(__atomic_compare_exchange_n(&s, &s, 1, 0, 0, 0)), T(__atomic_test_and_set(&c, 0)));
  __typeof__(__atomic_fetch_or(&ul, 4, 0)) w = 5; printf("%zu\n", sizeof w);
  return 0;
}
