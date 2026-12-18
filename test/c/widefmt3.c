int sprintf(char *, const char *, ...);
int printf(const char *, ...);
typedef __WCHAR_TYPE__ wchar_t;
typedef __WINT_TYPE__ wint_t;
void f(char *b, int *ip, wchar_t *wp, unsigned *up, long l, wint_t wi, int i) {
    sprintf(b, "%ls", ip);
    sprintf(b, "%ls", wp);
    sprintf(b, "%ls", up);
    printf("%lc", wi);
    printf("%lc", i);
    printf("%lc", l);
    printf("%d", l);
    printf("%S", ip);
    printf("%C", i);
}
