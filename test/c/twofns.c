__attribute__((nocf_check)) void fc(void), fd(void);
__attribute__((nonnull)) void fe(int), ff(char *);
__attribute__((sentinel)) void fg(int, ...), fh(int);
void fi(int), __attribute__((nonnull)) fj(int);
__attribute__((noreturn)) void fk(void), fl(void);
__attribute__((vectorcall)) void fm(int, ...), fn2(int);
__attribute__((alloc_size(1))) void *fo(int), *fp(char *);
__attribute__((format(printf, 1, 2))) int fq(const char *, ...), fr(int, ...);
__attribute__((vectorcall)) void a1(void), a2(void);
__attribute__((vectorcall)) void a3(int, ...), a4(int, ...);
__attribute__((nonnull)) void a5(int), a6(int);
__attribute__((nonnull(1))) void a7(int), a8(char *);
__attribute__((sentinel)) void a9(void), a10(int);
__attribute__((cold, nonnull)) int *a11(int), a12(char *, int);
__attribute__((format(printf, 1, 2))) int a13(const char *, ...), __attribute__((cold)) a14(int, ...);
__attribute__((regcall)) void a15(int, ...), *a16(int);
__attribute__((nocf_check, nonnull)) void a17(void), a18(void);
void a19(char *), __attribute__((nonnull(2))) a20(char *);
__attribute__((vectorcall)) void b1(int), b2(int, ...);
__attribute__((swiftcall)) void b3(int, ...), b4(int);
void fi(int), __attribute__((nonnull)) fj(int);
int v1, __attribute__((unused)) w1;
int v2, __attribute__((aligned(8))) *w2;
void u1(int), __attribute__((cold)) u2(void);
int v3 = 1, __attribute__((deprecated)) w3 = 2;
__attribute__((hot, cold)) void n3(void), n4(void);   // a type attribute's error by each declarator (moved from attrscopes2.c)
int main(void) { int v4, __attribute__((unused)) w4 = 0; return w3 + v4 + w4; }
