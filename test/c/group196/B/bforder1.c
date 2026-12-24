/* the words of designated bit-fields in the order that the items are written (1.6.196) */
struct S { unsigned two : 2; signed one : 1; int k; unsigned one2 : 1; } ;
struct T { int two : 2; int one2 : 1; };
#define M 300
struct T a = { .one2 = 1, .two = 300 };
struct T b = { .one2 = M, .two = 301 };
int f(void) { struct T c = { .one2 = 1, .two = 300 }; struct T d = { .one2 = 5, .two = M }; return c.two + d.two; }
struct N { struct T t; unsigned u : 2; };
struct N n1 = { .u = 9, .t = { .one2 = 6, .two = M } };
int g(void) {
  struct S s = { .one2 = 4, .two = 9, 2, .k = 7 };
  struct N n = { .u = 9, .t.one2 = 6, .t.two = 301 };
  struct T a3[2] = { [1] = { .one2 = 7, .two = 11 }, [0] = { 12, 13 } };
  return s.k + n.u + a3[0].two;
}
int main(void) { return 0; }
