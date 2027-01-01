// THE FORMS OF THE INITIALIZER AND OF THE DELETE (1.6.219)
struct B { virtual ~B(); }; struct D : B { };
void a2() { int *p = new int[2]; { int *p = new int; delete p; { int *p = 0; delete[] p; } } delete p; }
void a3() { B *b = new D[2]; delete b; auto q = new int[4]; delete q; int *r{new int[2]}; delete r; int *s(new int[2]); delete s; int *t = {new int[2]}; delete t; }
void a4() { const int *c = new int[2]; delete c; int *u = (new int[2]); delete u; int *v = (int *)new int[2]; delete v; }
void a5() { typedef int A2[2]; int *p = new A2; delete p; int *w = new (int[2]); delete w; }
void a6() { int *q = 0, *z = new int[2]; delete (z); int *y = new int; delete[] y; int *x = ::new int[2]; ::delete x; }
void a7(int c) {
  int *p = c ? new int[2] : new int[3]; delete p;
  int *q =
    new int[2];
  if (c)
    delete
      q;
  else delete[] q;
}
int main() { if (int *p = new int[2]) delete p; auto l = [] { int *p = new int[2]; delete p; }; l(); return 0; }
