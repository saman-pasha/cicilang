// C's const objects of thread storage are constants of the thread's data (1.6.172), read in two threads
#include <stdio.h>
#include <pthread.h>
static _Thread_local const int t1 = 3;
_Thread_local const int t2 = 4;
static __thread const char tn[4] = "abc";
_Thread_local int t3 = 5;
extern _Thread_local const int t4;
_Thread_local const int t4 = 6;
static int use(void) { static _Thread_local const int sl = 7; static _Thread_local int sm = 8; return t1 + t2 + tn[0] + t3++ + t4 + sl + sm++; }
static void *run(void *p) { int *o = p; o[0] = use(); o[1] = use(); return 0; }
int main(void) {
  int a[2]; pthread_t t;
  printf("%d %d\n", use(), use());
  pthread_create(&t, 0, run, a); pthread_join(t, 0);
  printf("%d %d %d\n", a[0], a[1], use());
  return 0;
}
