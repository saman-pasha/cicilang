struct S { int a; double d; int f(); };
int gi = 3; struct R { int &r; }; constexpr R cr{gi};
constexpr int k = cr.r;
int S::*pm = &S::a;
int S::**p1 = &pm;
int S::**p2 = &gi;
double S::*pd = &S::d;
int S::**p3 = &pd;
void g() { static int st; constexpr R sr{st}; (void)sr;
  int **q = &pm; void *v = &pm; (void)v; (void)q; int S::**w; w = &pd; }
void h(int S::**); void t() { h(&pd); h(&pm); h(&gi); }
int (S::**fp)() = &pm;
