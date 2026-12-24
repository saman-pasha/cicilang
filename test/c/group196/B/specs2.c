inline int a1, b1;
inline int a2, f2(void), *c2;
typedef inline int F3(void);
typedef int F4(void); inline F4 f4;
typedef int *P5; restrict P5 p5;
restrict struct S6 { int a; } s6;
restrict unsigned long u7, v7;
int f8(restrict int a);
int f9(extern int a, typedef int b);
struct M10 { extern int a, c; register int d; };
struct M11 { static inline int f; };
static extern register int x12;
int f13(void) { for (static int i = 0; i < 3; i++) { } return 0; }
inline void (f14)(void) {}
inline void (*g15(void))(int);
int main(void) { return 0; }
