/* a built-in's boolean value is a _Bool (1.6.218, ccl_type_canon_/2) */
#define IS(e) _Generic((e), _Bool: 1, int: 2, default: 3)
int printf(const char *, ...);
int main(void) { int x, y = 3; int *p = &x; static char c; long double ld = 1; volatile int v = 0;
  printf("%d%d%d%d%d\n", IS(__builtin_add_overflow(1, 2, &x)), IS(__builtin_sadd_overflow(1, 2, &x)), IS(__atomic_test_and_set(&c, 0)), IS(__atomic_is_lock_free(4, &x)), IS(__atomic_always_lock_free(4, 0)));
  printf("%d%d%d%d%d%d\n", IS(__sync_bool_compare_and_swap(&x, 1, 2)), IS(__atomic_compare_exchange_n(&x, &y, 1, 0, 0, 0)), IS(__atomic_compare_exchange(&x, &y, &y, 0, 0, 0)), IS(!y), IS(y == 1), IS((_Bool)1));
  printf("%d%d%d%d\n", IS(__builtin_isnan(1.0)), IS(__builtin_unpredictable(1)), IS(__builtin_constant_p(1)), IS(__builtin_signbit(1.0)));
  return 0; }
