_Atomic int a; int i, r; const int c = 1; struct S { int x; } s; void *v; _Atomic(struct S) as;
int f1(void) { return __atomic_load_n(&a, 5); }
void f2(void) { __atomic_store_n(&a, 1, 5); }
int f3(void) { return __atomic_exchange_n(&a, 1, 5); }
int f4(void) { return __atomic_fetch_add(&a, 1, 5); }
int f5(void) { int e = 0; return __atomic_compare_exchange_n(&a, &e, 1, 0, 5, 5); }
void f6(void) { __atomic_load(&a, &r, 5); }
int f7(void) { return __sync_fetch_and_add(&a, 1); }
int f8(void) { return __c11_atomic_load(&i, 5); }
void f9(void) { __c11_atomic_store(&i, 1, 5); }
void f10(void) { __atomic_store_n(&c, 1, 5); }
void f11(void) { __atomic_fetch_add(&s, 1, 5); }
void f13(void) { __atomic_load_n(i, 5); }
int f14(void) { return as.x; }
int f15(_Atomic(struct S) *p) { p->x = 1; return p->x; }
int f16(void) { struct S t = as; return t.x; }
void f17(void) { a &= 3; a = a + 1; as = s; int *p = (int *)&a; (void)p; }
