/* aarch64's atomic operations, which clang calls out of line on Linux where the CPU has no LSE (1.6.164; the driver gate) */
int c;
int bump(void) { return __atomic_fetch_add(&c, 1, __ATOMIC_SEQ_CST); }
int swp(int v) { return __atomic_exchange_n(&c, v, __ATOMIC_SEQ_CST); }
_Bool cas(int *e, int v) { return __atomic_compare_exchange_n(&c, e, v, 0, __ATOMIC_SEQ_CST, __ATOMIC_SEQ_CST); }
long long big(long long *p) { return __atomic_fetch_or(p, 3, __ATOMIC_RELAXED); }
