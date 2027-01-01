#include <lk_macstring.h>
struct S { int a; char b[8]; };
#define ZERO(p, n) memset(p, 0, n)
#define OWN(d, s) __builtin_memcpy(d, s, sizeof(struct S *))
#define OWN2(d, s, n) __builtin_memcpy(d, s, n)
void g(struct S *s, char *d, const char *src) {
    __builtin___memset_chk(s, 0, sizeof(struct S *), 8);
    __builtin___memset_chk(s, 0, sizeof(s), 8);
    __builtin_memset(s, 0, sizeof(struct S *));
    ZERO(s, sizeof(struct S *));
    ZERO(s, sizeof(s));
    OWN(s, s);
    OWN2(s, s, sizeof(struct S *));
    OWN2(s, s, sizeof(s));
    memmove(s, s, sizeof(struct S *));
    strncpy(d, src, sizeof(d));
    bzero(s, sizeof(struct S *));
    bzero(s, sizeof(s));
}
int main(void) { return 0; }
