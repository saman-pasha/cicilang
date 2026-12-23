// the words of a new-expression's items at their lines (1.6.196)
struct P { signed char a; int b; };
struct Q { signed char a; int b; Q(signed char x, int y) : a(x), b(y) {} };
struct R { signed char a; R(signed char x) : a(x) {} };
int f(double d) {
  int *k = new int(4.5);
  R *q = new R(303);
  Q *q1 = new Q(
    303,
    3.5);
  int *k1 = new int(
    4.5);
  int *a = new int[2]{ 1, 3 };
  P *p = new P{ 1, 2 };
  signed char *c = new signed char(
     300);
  int r = q->a + *k + q1->a + *k1 + a[0] + p->a + *c;
  delete c; delete p; delete[] a; delete k1; delete q1; delete q; delete k; return r;
}
int main() { return f(1); }
