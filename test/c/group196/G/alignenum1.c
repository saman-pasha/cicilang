#include <ctype.h>
#include <pthread.h>
#include <stdio.h>
_Alignas(PTHREAD_CREATE_DETACHED) int a;
_Alignas(PTHREAD_MUTEX_ERRORCHECK_NP + 1) int b;
int c __attribute__((aligned(PTHREAD_MUTEX_ERRORCHECK_NP + 1)));
int d __attribute__((aligned(_ISalpha + 1)));
int main(void) { return a + b + c + d; }
