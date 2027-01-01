#include <lk_macstring.h>
int puts(const char *);
static void f(char *dst, const char *src, unsigned n) {
    char buf[40]; buf[0] = 0;
    char one[1]; one[0] = 0;
    n + 1;
    strncat(buf, src, sizeof(buf));
    strncat(buf, src, sizeof(buf) - 1);
    strncat(buf, src, sizeof buf - strlen(buf));
    strncat(buf, src, sizeof(buf) - strlen(buf) - 1);
    strncat(buf, src, strlen(src));
    strncat(dst, "abc", 3);
    strncat(dst, src, n);
    strncat(buf, src, 40);
    strncat(buf, src, sizeof(src));
    strncat(buf, src, sizeof(src) - 1);
    __builtin_strncat(buf, src, sizeof(buf));
    strncat(dst, src, sizeof(dst));
    strncat(dst, src, sizeof(dst) - strlen(dst));
    strncat(dst, src, sizeof(src));
    strncat(one, src, sizeof(one));
    strncat((char *)buf, (const char *)src, (size_t)sizeof(buf));
    strncat(buf, src, sizeof(buf) - strlen(dst));
    puts(buf);
}
int main(void) { char d[64]; d[0] = 0; f(d, "", 0); return 0; }
