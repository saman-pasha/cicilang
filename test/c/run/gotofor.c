/* A goto into a for that declares its variables (1.6.126): the jump passes the declaration, whose objects hold no value
   yet, and the loop goes on from the label -- C17 6.8.6.1 constrains a jump into a variably modified type's scope alone.
   And the compiler's version strings, which are macros. */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

static int into_for(int c) {
    int r = 0;
    int first = 1;
    goto in;
    for (int i = 0; i < c; i++) {
        r += 10;
    in:
        if (first) { first = 0; r += 1; break; }
        r += 100;
    }
    return r;
}

static int into_two(int c) {
    int r = 0, pass = 0;
    goto in;
    for (int i = 0, j = 7; i < c; i++, j--) {
        r += j;
    in:
        if (pass++ == 0) { r += 1000; break; }
    }
    return r;
}

static int kept_memory(int c) {
    char *s = strdup("held");
    int n = 0, once = 1;
    goto in;
    for (unsigned k = 0; k < (unsigned)c; k++) {
        n += (int)strlen(s);
    in:
        if (once) { once = 0; n += 2; break; }
    }
    free(s);
    return n;
}

int main(void) {
    printf("%d %d %d\n", into_for(3), into_two(3), kept_memory(3));
    const char *v = __VERSION__, *cv = __clang_version__;
    printf("%d %d\n", v[0] != 0, cv[0] != 0);
    return 0;
}
