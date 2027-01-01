/* lj_fn_value.c (1.6.17, 1.6.196): a function that may longjmp, stored in a table of functions as a value: its jump would
   land where no call of it is followed -- refused */
#include <setjmp.h>
#include <signal.h>
static jmp_buf env;
static void handler(int s) { longjmp(env, s); }
struct ops { const char *name; void (*run)(int); };
int main(int argc, char **argv) { struct ops o; o.name = "h"; o.run = argc > 5 ? 0 : handler; if (setjmp(env)) return 0; if (o.run) o.run(SIGINT); return 1; }
