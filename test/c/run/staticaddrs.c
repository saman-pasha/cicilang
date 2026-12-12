/* A STATIC LOCAL'S ADDRESS IN ANOTHER STATIC LOCAL'S INITIALIZER (1.6.131; C17 6.6/9, an address constant): the object,
   its member, its element and a pointer into it. The lowering named the file's symbol of that name, `@s', which nothing
   defines, and LLVM's parser refused the unit; a static local is the function's private global. A global of the same
   name stays the global's where the function declares none. cicilang++ builds this file too */
#include <stdio.h>
struct S { int a; int b; int c[3]; };
static int x = 100;
static int first(void) {
    static struct S s = { 1, 2, { 3, 4, 5 } };
    static int *pb = &s.b;
    static int *pc = &s.c[2];
    static int *pe = s.c + 1;
    static struct S *ps = &s;
    static int x = 5;
    static int *px = &x;
    return ++*pb + ++*pc + ++*pe + ++*px + ps->a;
}
static int second(void) {
    static int *gx = &x;                 /* the file's x: this function declares none */
    static int arr[4] = { 10, 20, 30, 40 };
    static int *mid = &arr[2];
    static int (*row)[4] = &arr;
    static char text[] = "abc";
    static char *last = &text[2];
    return *gx + *mid + (*row)[3] + *last;
}
static int third(void) {
    static struct S s = { 7, 8, { 9, 10, 11 } };   /* another function's s: its own symbol */
    static int *pa = &s.a;
    {
        static int inner = 2;
        static int *pi = &inner;
        return *pa + ++*pi;
    }
}
int main(void) {
    int a = first();
    int b = first();
    printf("%d %d %d %d %d\n", a, b, second(), third(), third());
    return 0;
}
