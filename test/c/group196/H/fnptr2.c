/* a function that may longjmp taken as a value: refused, longjmp_fn_value */
#include <setjmp.h>
#include <stdio.h>
#include <stdlib.h>
static jmp_buf env;
static void fail(const char *m) { puts(m); longjmp(env, 1); }
static void (*const on_error)(const char *) = fail;
int main(void) {
    if (setjmp(env)) { puts("back"); return 0; }
    on_error("bad");
    return 1;
}
