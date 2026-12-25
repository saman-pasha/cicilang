struct A { int a; int m(); }; A f(); A g(int); A h(int = 0); extern A k(); struct S { A z(); int t() { return z.a; } }; A f2(...); template <class T> A tf(); void v0();
int t1() { return f.a; }
int t2() { return g.a; }
int t4() { return k.m(); }
int t5() { return f2.a; }
int t6() { return tf<int>.a; }
int t7() { return v0.a; }
int t8() { return f.zz; }
int t9() { return (f).a; }
int t10(A (*p)()) { return p.a; }
int t11(A (*p)()) { return p->a; }
int t12() { return f->a; }
int i(); int t13() { return i.a; }
