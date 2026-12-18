#include <lk_macstdio.h>
int f(char *d, int n) {
    char b[8];
    sprintf(b, "%d", n);
    int r = sprintf(d, "%s",
                    "x");
    return r + (sprintf)(b, "y");
}
int g(char *d, __builtin_va_list ap) { return vsprintf(d, "%d", ap); }
int (*fp)(char *, const char *, ...) = sprintf;
int main(void) { char b[8]; return sprintf(b, "z") + snprintf(b, 8, "q"); }
