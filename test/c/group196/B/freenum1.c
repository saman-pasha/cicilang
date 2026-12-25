#include <stdlib.h>
#include <pthread.h>
void a1(void) { free(3); }
void a2(void) { free((void *)3); }
void a3(void) { free((void *)0x10); free((int *)3); free(0); free((void *)0); }
void a4(void) { free('a'); free((char *)(void *)3); }
void a5(void) { void *p = malloc("8"); p = calloc(1.5, 1); malloc(2.5); free(p); }
static void *worker(int *c) { return 0; }
void a6(int *c) { pthread_t t; pthread_create(&t, NULL, worker, c); }
