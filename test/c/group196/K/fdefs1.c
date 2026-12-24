#include <stdio.h>
#include <stdlib.h>
#ifndef TWO
int shared; int arr[4]; static int mine; int other(void); void bump(void);
inline int in1(int x) { return x + 1; }
extern inline int in2(int x) { return x + 2; }
int main(void) { shared = 5; bump(); arr[2] = 7; printf("%d %d %d %d %d\n", shared, arr[2], mine, other(), in1(1) + in2(1)); return 0; }
int in2(int x) { return x + 20; }
#endif
int calls; __attribute__((no_instrument_function)) void __cyg_profile_func_enter(void *f, void *c) { calls++; }
__attribute__((no_instrument_function)) void __cyg_profile_func_exit(void *f, void *c) { calls += 100; }
__attribute__((noinline)) int one(int x) { if (x) return 1; return 2; }
int shared; int other(void) { return one(0) + one(1); } void bump(void) { shared++; if (calls > 100000) abort(); }
__attribute__((destructor, no_instrument_function)) static void end(void) { printf("calls %d\n", calls); }
