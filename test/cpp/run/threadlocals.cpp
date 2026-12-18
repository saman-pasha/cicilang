// a block's thread_local objects (1.6.172): static by [dcl.stc]/4 with no storage class, a run-time initializer made once a thread
// under the thread's own guard, a const one a constant of the thread's data -- in the first thread and in two more, one after the other
#include <cstdio>
#include <pthread.h>
int calls = 0;
int f() { return 6 + calls++; }
int use() { thread_local int sm = 8; thread_local const int sd = f(); static thread_local int ss = f(); static thread_local const int sc = 3; return sm++ + sd + ss++ + sc; }
thread_local int tg = 5;
static thread_local const int tc = 4;
thread_local const int te = 2;
void *run(void *p) { int *out = (int *)p; out[0] = use(); out[1] = use(); out[2] = tg++ + tc + te; return 0; }
int main() {
  int a[3], b[3];
  std::printf("%d %d %d\n", use(), use(), tg++ + tc + te);
  pthread_t t;
  pthread_create(&t, 0, run, a); pthread_join(t, 0);
  pthread_create(&t, 0, run, b); pthread_join(t, 0);
  std::printf("%d %d %d\n", a[0], a[1], a[2]);
  std::printf("%d %d %d\n", b[0], b[1], b[2]);
  std::printf("%d %d %d %d\n", use(), tg, calls, (int)sizeof(tc));
  return 0;
}
