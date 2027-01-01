#include <stdio.h>
const char *s = __PRETTY_FUNCTION__;
static const char *t = __func__;
static const char *u[] = { __FUNCTION__, &__func__[0] };
int main(void) { printf("[%s] [%s] [%s] [%s] %zu\n", s, t, u[0], u[1], sizeof(*t)); return 0; }
