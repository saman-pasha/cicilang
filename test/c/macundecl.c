#define _GNU_SOURCE
#include <stdio.h>
#include <stdlib.h>
#include <lk_macstring.h>
struct S { int a; char b[8]; };
typedef struct S T;
typedef unsigned char byte;
int g(struct S *s, char *d, const char *src, int *ip, T *tp, byte *bp) {
    char buf[16]; struct S loc; struct S *q = &loc;
    memset(s, 0, sizeof(s));
    memcpy(d, src, sizeof(d));
    memset(ip, 0, sizeof(ip));
    int r = memcmp(d, src, sizeof(src));
    strncpy(d, src, sizeof(d));
    memset(s, 0, sizeof(struct S *));
    memmove(d, src, sizeof d);
    bzero(d, sizeof(d));
    memset(tp, 0, sizeof(tp));
    memset(bp, 0, sizeof(bp));
    memset(&q, 0, sizeof(&q));
    memcpy(tp, s, sizeof(T *));
    memcpy(&loc, s, sizeof(struct S *));
    r += strncmp(d, src, sizeof(src));
    memset(buf, 0, sizeof(buf));
    memset(&loc, 0, sizeof(loc));
    memset(s, 0, sizeof(*s));
    memset((void *)s, 0, sizeof(s));
    memcpy(ip, d, sizeof(int *));
    __builtin_memset(ip, 0, sizeof(ip));
    char ch; union U { int i; char c; } uu, *up = &uu;
    memset(&ch, 0, sizeof(&ch));
    memset(up, 0, sizeof(union U *));
    memcpy(d, s, sizeof(struct S *));
    memset(s, 0, sizeof(union U *));
    mempcpy(d, src, sizeof(d));
    r += bcmp(d, src, sizeof(d)) + strncasecmp(d, src, sizeof(src));
    char *dup = strndup(src, sizeof(src)); r += dup != 0; free(dup);
    return r;
}
int main(void) {
    struct S a = {1, "ab"}; T b = {2, "cd"}; char d[16] = "x"; int i[4] = {0}; byte y[8] = {0};
    printf("%d %d\n", g(&a, d, "0123456789abcdef", i, &b, y) != 0, a.a);
    return 0;
}
