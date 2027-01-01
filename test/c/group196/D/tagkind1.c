struct S { int a; }; struct N;
struct S s; int f(struct S *p) { union S { int b; float c; } u; u.b = p->a; { enum S { X = 3 } e = X; u.b += e; } return u.b; }
struct T { struct S2 { int k; } in; struct N *n; }; struct N { int z; };
int g(void) { struct Q { int a; } q = { 1 }; return q.a; } int h(void) { union Q { int a; } q = { 2 }; return q.a; }

int z(void) { struct S; struct S { char c; }; return sizeof(struct S); }
typedef struct S S; typedef enum E { A } E; enum E e = A; struct P { int x; } p1, *p2 = &p1; struct P p3;
static int v; extern int v; static int w(void); int w(void) { return 1; } int w(void); extern int y; int y = 2; int y;
static int q1; static int q1 = 4; extern int ex1; void t(void) { static int ex1; extern int ex1b; (void)ex1; }
int main(void) { s.a = 5; return f(&s) != 8 || g() + h() != 3 || z() != 1 || w() + y + v + q1 != 7; }
