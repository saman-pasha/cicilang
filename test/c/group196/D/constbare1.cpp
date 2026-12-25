struct S {
 int f() { return 1; }
 int g() const { return this->f(); }
 int h() const { return f() + 1; }
 static int k() { return f(); }
 int v;
 void m() const { v = 1; }
 int f2(int) { return 2; }
 int f2(long, int) { return 2; }
 int h2() const { return f2(1); }
};
struct B0 { int bb(); int cc(int); }; int bb(); int dd();
struct T : B0 {
 int a() const { return bb(); }
 int b() const { return cc("x"); }
 int c() const { return dd(); }
 int d() const { auto l = [this] { return e(); }; return l(); }
 int e();
};
int use(const T &t, const T *p) { return t.bb() + p->bb(); }
