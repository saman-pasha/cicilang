/* cicilang 1.6.214: the counts of the atomic builtins' arguments; GCC's __sync ones take more */
int k; _Atomic int at;
int f1(void) { return __atomic_load_n(&k); }
int f2(void) { return __atomic_fetch_add(&k, 1, 2, 3); }
int f3(void) { return __c11_atomic_load(&at); }
int f4(void) { return __sync_fetch_and_add(&k, 1, 2); }
void f5(void) { __atomic_thread_fence(); __atomic_compare_exchange_n(&k, &k, 1, 0, 5); }
void f6(int *p) { __sync_synchronize(p); __sync_lock_release(p, p); __sync_val_compare_and_swap(p, 1, 2, p); }
