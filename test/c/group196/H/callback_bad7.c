/* ... that finds a pointer changed since the setjmp */
#include <setjmp.h>
#include <signal.h>
#include <stdlib.h>
static sigjmp_buf env;
static void on(int s) { siglongjmp(env, s); }
int main(void) { char *p = NULL; if (sigsetjmp(env, 1)) { free(p); return 0; } signal(SIGUSR1, on); p = malloc(4); raise(SIGUSR1); free(p); return 1; }
