/* a thread's object of external linkage that two units name: made once in a thread, of the value that its own unit gives, and dropped once (1.6.214) */
#include "tlsunit.h"
#include <pthread.h>
_Thread_local vector<int> v = [int; 7, 8];
_Thread_local vector<int> u[2];
static void *th(void *p) { (void)p; addv(3); push(u[1], 4); printf("%d %d\n", (int)len(v), (int)len(u[1])); return 0; }
static void *th2(void *p) { (void)p; push(v, 3); printf("%d\n", addv(1)); return 0; }
int main(void) { pthread_t t; printf("%d\n", addv(1)); pthread_create(&t, 0, th, 0); pthread_join(t, 0); pthread_create(&t, 0, th2, 0); pthread_join(t, 0); printf("%d %d\n", addv(2), (int)len(u[0])); return 0; }
