typedef struct { int a; } T; typedef struct { int a; } T2; typedef union { int u; float f; } U1; typedef union { int u; float f; } U2;
struct { int n; struct { int k; } in; } big = { 1, { 2 } }, arr[3]; struct { int n; struct { int k; } in; } big2 = { 3, { 4 } };
struct A { struct { int x; }; union { int y; float z; }; }; struct B { struct { int x; }; union { int y; float z; }; };
enum { E1 = sizeof(struct { int a; }) , E2 = sizeof(struct { int a; int b; }) };
static struct { const char *name; int v; } tab1[] = { { "a", 1 }, { "b", 2 } }; static struct { const char *name; int v; } tab2[] = { { "c", 3 } };
extern int printf(const char *, ...);
T mk(int a) { T t = { a }; return t; } T2 mk2(int a) { return (T2){ a }; }
int fu(U1 u) { return u.u; } U2 gu(void) { U2 u = { 9 }; return u; }
#define SW(a, b) do { struct { int t; } s = { a }; a = b; b = s.t; } while (0)
int main(void) {
  struct A a = { { 5 }, { 6 } }; struct B b = { { 7 }, { 8 } }; U1 u = { 11 };
  int p = 1, q = 2; SW(p, q); SW(q, p); SW(p, q);
  struct { int i; char c; } l1 = { 1, 'x' }; { struct { int i; char c; } l1 = { 2, 'y' }; printf("%d %c\n", l1.i, l1.c); }
  arr[1] = big; arr[1].in.k += 5; __typeof__(big) cp = arr[1]; __typeof__(big2) cp2 = big2;
  printf("%d %d %d %d %d %d\n", a.x, a.y, b.x, b.y, mk(3).a, mk2(4).a);
  printf("%d %d %d %d %d %d %c\n", fu(u), gu().u, p, q, cp.in.k, cp2.in.k, l1.c);
  printf("%s %d %s %d %d %d\n", tab1[1].name, tab1[1].v, tab2[0].name, (int)(sizeof tab1 / sizeof *tab1), E1, E2);
  return 0;
}
