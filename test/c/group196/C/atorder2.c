/* cicilang 1.6.214: such an order builds, and a relaxed fence is none */
#include <stdatomic.h>
#include <stdio.h>
atomic_int a = 3; int b = 5;
int main(void) {
  int e = 3, o = 3;
  atomic_load_explicit(&a, memory_order_release); atomic_store_explicit(&a, 3, memory_order_acquire); atomic_store(&a, 3);
  __atomic_load_n(&b, __ATOMIC_ACQ_REL); __atomic_store_n(&b, 9, __ATOMIC_ACQUIRE); __atomic_store_n(&b, 9, 5);
  atomic_thread_fence(memory_order_relaxed); atomic_signal_fence(memory_order_relaxed); atomic_thread_fence(memory_order_seq_cst);
  printf("%d %d %d\n", __atomic_load_n(&b, o), 0, atomic_compare_exchange_strong_explicit(&a, &e, 8, memory_order_acquire, memory_order_release));
  return atomic_load(&a);
}
