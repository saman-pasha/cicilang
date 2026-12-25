#include <stdatomic.h>
#include <stdbool.h>
#include <stdio.h>
#include <string.h>
struct P { int a, b; };
static atomic_int cnt; static _Atomic(char *) ap; static _Atomic(struct P) sp; static atomic_flag fl = ATOMIC_FLAG_INIT; static atomic_bool ab; static atomic_uchar uc; static atomic_size_t az; static _Atomic(const char *) cp; static _Atomic(double) ad;
static int g; static char *gp; static unsigned char gc; static void *vp; static _Atomic(void *) avp; enum e { A, B }; static _Atomic(enum e) ae;
int main(void) {
  char buf[4] = "abc"; int v = 0; char *q = buf; struct P p = { 1, 2 }, r; void *w = buf;
  atomic_init(&cnt, 5); atomic_store(&cnt, 'a'); atomic_fetch_add(&cnt, 2L); atomic_store(&cnt, 7.9); atomic_exchange(&cnt, true); printf("%d\n", atomic_load(&cnt));
  v = 1; printf("%d %d\n", atomic_compare_exchange_strong(&cnt, &v, 9), atomic_load(&cnt)); atomic_store(&ap, buf); atomic_store(&ap, 0); atomic_store(&ap, NULL); atomic_store(&ap, w); atomic_fetch_add(&ap, 1); printf("%s\n", atomic_load(&ap));
  q = buf + 1; printf("%d\n", atomic_compare_exchange_strong(&ap, &q, buf)); q = 0; atomic_compare_exchange_weak(&ap, &q, w); atomic_store(&sp, p); r = atomic_load(&sp); printf("%d %d\n", r.a, r.b);
  printf("%d", atomic_flag_test_and_set(&fl)); printf("%d\n", atomic_flag_test_and_set(&fl)); atomic_flag_clear(&fl); atomic_store(&ab, 5); atomic_store(&ab, buf); printf("%d\n", ab); atomic_store(&uc, 3); atomic_fetch_or(&uc, 12); printf("%d\n", uc);
  atomic_store(&az, sizeof buf); atomic_store(&cp, "lit"); atomic_store(&cp, buf); atomic_store(&ad, 3); printf("%zu %s %g\n", az, atomic_load(&cp), ad); atomic_store(&avp, buf); atomic_store(&avp, &p); atomic_store(&ae, 1); atomic_store(&ae, B); printf("%d\n", ae);
  __atomic_store_n(&g, 3, 5); __atomic_fetch_add(&g, 4, 5); v = 7; printf("%d ", __atomic_compare_exchange_n(&g, &v, 8, false, 5, 5)); __atomic_store(&g, &v, 5); __atomic_load(&g, &v, 5); int z = 11, o; __atomic_exchange(&g, &z, &o, 5); __atomic_compare_exchange(&g, &z, &o, 0, 5, 5); printf("%d %d\n", g, o);
  __atomic_store_n(&gp, buf, 5); __atomic_store_n(&gp, 0, 5); __atomic_store_n(&gp, buf, 5); __atomic_fetch_add(&gp, 1, 5); __atomic_exchange_n(&vp, buf, 5); printf("%s\n", gp);
  __sync_fetch_and_add(&g, 2); __sync_bool_compare_and_swap(&g, 13, 14); __sync_val_compare_and_swap(&gp, buf + 1, buf); __sync_lock_test_and_set(&gc, 1); __sync_lock_release(&gc); printf("%d %s %d\n", g, gp, gc);
  return 0; }
