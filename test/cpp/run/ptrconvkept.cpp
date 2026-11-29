// What C++'s pointer conversions keep (1.6.64): a pointer for a void pointer and for one of more qualifiers, a
// qualification conversion at a nested level, a cast of a void pointer, a string literal for a char pointer (clang++'s
// warning alone), a derived class's pointer for a base's, the member calls whose arguments fit, an overload set's, and
// NULL for a pointer, at an initializer, an assignment, a return, a call and a braced member; a member template beside a
// member, a base's member that a using-declaration brings in, and an own overload that fits where another does not
#include <stdio.h>
#include <stdlib.h>
struct B { int a; };
struct D : B { int d; };
struct O {
    int g(B *p) { return p->a; }
    static int s(const int *p) { return *p; }
    int t(const void *p) { return p != 0; }
    int u(const char *const *a) { return a[0][0]; }
    int w(int *p) { return *p + 1; }
    int w(char *p) { return *p + 2; }
    int h(int *p) { return w(p) + s(p); }
};
static int f(const void *p) { return p != 0; }
static int cnt(const volatile int *p) { return *p; }
struct T { template <class U> int g(U *p) { return (int)*p; } int g(int *p) { return *p + 100; } };
struct BB { int g(long *p) { return (int)*p + 10; } };
struct DD : BB { using BB::g; int g(int *p) { return *p + 200; } };
struct Q { int g(int *p) { return *p; } int g(const long *p) { return (int)*p + 300; } };
static const int *pick(int *p) { return p; }
static int first(char *s) { return s[0]; }
static int *none() { return NULL; }
struct P { int *m; };
int main() {
    int x = 5; void *v = &x; const void *cv = &x; const int *cp = &x;
    int *p = static_cast<int *>(malloc(sizeof(int))); *p = 7; int *q = (int *) v;
    int **pp = &p; const int *const *cpp = pp;
    char s[] = "abc"; char *sp = s; char **spp = &sp; const char *const *cs = spp;
    volatile int vx = 3; volatile int *vp = &vx;
    char *lit = "lit";
    O o; D d; d.a = 11; d.d = 0; char c = 'A'; O *op = &o;
    printf("%d %d %d %d\n", f(v), f(cv), f(cp), *q);
    printf("%d %d %c %d\n", **cpp, cnt(vp), cs[0][1], *pick(&x));
    printf("%d %d %d %d\n", o.g(&d), O::s(&x), o.t(cp), o.u(cs));
    printf("%d %d %d %s %c\n", o.w(&x), op->w(&c), o.h(&x), lit, first("z"));
    int *n1 = NULL; n1 = NULL; P pz = { NULL };
    printf("%d %d %d %d\n", n1 == NULL, f(NULL), none() == NULL, pz.m == NULL);
    T t; DD dd; Q qq; long l2 = 2;
    printf("%d %d %d %d %d\n", t.g(&l2), t.g(&x), dd.g(&l2), dd.g(&x), qq.g(&l2));
    free(p);
    return 0;
}
