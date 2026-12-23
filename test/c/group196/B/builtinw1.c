int g(void);
int f(int n) { __builtin_assume(g() == 1); __builtin_assume(n++ > 0); return n; }
int main(void) { return 0; }
int a1(void) { int i = 0, e = 0; signed char c = 0; int r = __atomic_compare_exchange_n(&i, &e, 9.7, 0, 5, 5); __atomic_store_n(&c, 300, 5); __sync_fetch_and_add(&c, 400); r += __atomic_fetch_add(&i, 1.5, 5); return r; }
int a2(void) { int i = 1; return __sync_fetch_and_nand(&i, 1) + __sync_nand_and_fetch(&i, 1); }
int a3(void) { return __builtin_cpu_supports("nosuch"); }
