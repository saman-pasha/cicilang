// parameters of function type and of array type (1.6.171; C17 6.7.6.3p7 and p8, [dcl.fct]/5): each is its pointer, in the
// function's own body, in its type and in a second declaration that writes the other form; and a parenthesized type's name
// in a parameter, which begins a function's parameters and no name's parentheses. Built as C and as C++
#include <stdio.h>
typedef int I;
typedef int fn_t(int);
typedef int row_t[2];
struct S { int a; };
static int inc(int x) { return x + 1; }
static int twice(int x) { return x * 2; }
static void dbl(int *p) { *p *= 2; }
static int of_s(struct S s) { return s.a + 100; }
static int apply(int f(int), int x) { return f(x); }
static int apply2(int f(int), int x) { int (*g)(int) = f; return g(x) + (*f)(x) + (f)(x) + (**f)(x); }
static int apply3(int f(int), int x) { return f ? f(x) : -1; }
static int apply4(fn_t f, fn_t *g, int x) { return f(x) + g(x); }
static void each(void visit(int *), int *a, int n) { for (int i = 0; i < n; i++) visit(&a[i]); }
static int swap_in(int f(int), int g(int), int x) { f = g; return f(x); }
static int size_fn(int f(int)) { return (int)(sizeof f == sizeof(void *)); }
static int size_arr(int a[8], row_t r, int m[][2]) { int **pa = &a; int **pr = &r; int (**pm)[2] = &m; return (int)(sizeof *pa == sizeof(void *)) + (*pr == r) + (*pm == m); }
static int unnamed(I (I), int (struct S));
static int unnamed(I f(I), int g(struct S)) { struct S s = {5}; return f(1) + g(s); }
int both(int g(int), int (*h)(int));
int both(int (*g)(int), int h(int)) { return g(1) + h(2); }
int rows(int a[], int m[][2], char *argv[]);
int rows(int *a, int (*m)[2], char **argv) { return a[1] + m[1][1] + argv[0][0]; }
static int nested(int outer(int inner(int), int), int x) { return outer(inc, x); }
static int outer1(int f(int), int x) { return f(f(x)); }
static fn_t *pick(int which) { return which ? inc : twice; }
static int ret_fn(int (*choose(int which))(int), int x) { return choose(1)(x) + choose(0)(x); }
struct Ops { int (*op)(int); };
static int through(struct Ops o, int f(int), int x) { o.op = f; return o.op(x); }
int main(void) {
  int a[2] = {1, 2}; int m[2][2] = {{1, 2}, {3, 4}}; char s[] = "A"; char *av[] = {s}; struct Ops o = {0};
  each(dbl, a, 2);
  printf("%d %d %d %d %d\n", apply(inc, 1), apply2(inc, 1), apply3(inc, 1), apply3(0, 1), apply4(inc, twice, 3));
  printf("%d %d %d %d %d\n", a[0], a[1], swap_in(inc, twice, 5), size_fn(inc), size_arr(a, a, m));
  printf("%d %d %d\n", unnamed(inc, of_s), both(inc, twice), rows(a, m, av));
  printf("%d %d %d\n", nested(outer1, 3), ret_fn(pick, 4), through(o, twice, 6));
  return 0;
}
