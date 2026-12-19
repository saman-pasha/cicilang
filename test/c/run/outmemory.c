/* outmemory.c -- memory and places through out-parameters (1.6.128), built as C and as C++. A pointer whose address an
   allocating function takes holds new memory after the call -- the C library's asprintf, posix_memalign, getline and
   open_memstream, a record that regcomp fills, and the program's own function that stores new memory through `*out' --
   and the result's test says on which road it holds none. The end pointer of strtol and the save pointer of strtok_r
   hold a place in the string. Each address made the pointer an anchor, which no rule followed: a leak was built, and
   the program's own allocator was `no owner behind: '*out''. */
#ifndef _GNU_SOURCE   /* clang++ defines it, and its word of a definition again is said (1.6.179) */
#define _GNU_SOURCE
#endif
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <regex.h>

typedef struct foo { int n; char name[8]; } foo;

/* the program's own allocators: a call's result, a local that holds one, two pointers with the first freed where the
   second fails, a handle, a result that the pointer's own test gives */
static int make(char **out, const char *t) { *out = (char *)malloc(strlen(t) + 1); if (!*out) return -1; strcpy(*out, t); return 0; }
static int foo_create(foo **out, int n) {
    foo *f = (foo *)malloc(sizeof *f);
    if (!f) return -1;
    f->n = n; strcpy(f->name, "foo");
    *out = f;
    return 0;
}
static int twice(const char *s, char **a, char **b) {
    *a = strdup(s);
    if (!*a) { *b = NULL; return -1; }
    *b = strdup(s);
    if (!*b) { free(*a); *a = NULL; return -1; }
    return 0;
}
static int open_log(FILE **out, const char *path) { *out = fopen(path, "w"); return *out ? 0 : -1; }

/* a place through an out-parameter of the C library: the number's end, kept in a local and handed on by a flow */
static long number(const char *s, const char **rest) { char *end; long v = strtol(s, &end, 10); *rest = end; return v; }

int main(void) {
    char *p;
    if (make(&p, "made") != 0) return 1;
    foo *f;
    if (foo_create(&f, 3) < 0) { free(p); return 1; }
    char *a, *b;
    if (twice("two", &a, &b)) { free(p); free(f); return 1; }
    printf("%s %d %s %s %s\n", p, f->n, f->name, a, b);
    free(p); free(f); free(a); free(b);
    FILE *log;
    if (open_log(&log, "/dev/null") != 0) return 1;
    fputs("x\n", log);
    fclose(log);

    char *s;
    if (asprintf(&s, "%d-%s", 7, "seven") < 0) return 1;
    char *t;
    int r = asprintf(&t, "%s!", s);
    if (r < 0) { free(s); return 1; }
    printf("%s %s %d\n", s, t, r);
    free(s); free(t);

    void *block;
    if (posix_memalign(&block, 64, 128)) return 1;
    memset(block, 0, 128);
    printf("%d\n", (int)(((size_t)block) % 64));
    free(block);

    char *buf; size_t len;
    FILE *ms = open_memstream(&buf, &len);
    if (!ms) return 1;
    fputs("line one\nline two\n", ms);
    fclose(ms);
    FILE *in = fmemopen(buf, len, "r");
    if (!in) { free(buf); return 1; }
    char *line = NULL; size_t cap = 0; int lines = 0, chars = 0;
    while (getline(&line, &cap, in) != -1) { lines++; chars += (int)strlen(line); }
    fclose(in);
    printf("%d %d %d\n", (int)len, lines, chars);
    free(line);
    free(buf);

    regex_t re;
    if (regcomp(&re, "a+b", REG_EXTENDED) != 0) return 1;
    printf("%d %d\n", regexec(&re, "caab", 0, NULL, 0) == 0, regexec(&re, "cb", 0, NULL, 0) == 0);
    regfree(&re);

    const char *rest;
    long v = number("42px", &rest);
    char text[16] = "k=v;w";
    char *save;
    char *k = strtok_r(text, "=", &save);
    char *val = strtok_r(NULL, ";", &save);
    printf("%ld %s %s %s %s\n", v, rest, k, val, save);
    return 0;
}
