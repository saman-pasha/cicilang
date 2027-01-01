/* a tag's kind goes with its block: the next block's of the name is another, and the file's is there again; -DK, each misuse */
#include <stdio.h>
struct T { int a; };
enum E { ONE = 1 };
static int f(void) {
    int n = 0;
    { union T { int b; char c[4]; } u = { 5 }; n += u.b; { enum T { X = 7 }; n += X; } union T v = u; n += v.b; }
    { enum T { Y = 9 }; n += Y; }
    { struct E { int z; } e = { 3 }; n += e.z; }
    struct T t = { 2 }; enum E e = ONE;
    return n + t.a + e;
}
#if K == 1
static int g(union T *p) { return p != 0; }
#elif K == 2
static int g(void) { union T; { union T *p = 0; return p == 0; } }
static int h(struct E *p) { return p != 0; }
#elif K == 3
static int g(void) { { enum F { Z }; } struct F { int q; } s = { 1 }; union F *p = 0; return s.q + (p == 0); }
#endif
int main(void) { printf("%d\n", f()); return 0; }
