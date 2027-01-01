/* a handler's jump out of a frame that holds new memory */
#include <setjmp.h>
#include <signal.h>
#include <stdlib.h>
static sigjmp_buf env;
static void on(int s) { siglongjmp(env, s); }
static void work(void) { char *p = malloc(4); if (!p) return; raise(SIGUSR1); free(p); }
int main(void) { signal(SIGUSR1, on); if (sigsetjmp(env, 1)) return 0; work(); return 1; }
