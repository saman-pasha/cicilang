// a member function's candidates and the parameter that an argument misfits (1.6.196)
struct U { int x; };
struct S { void k(int); void u(U u); void p(int *q); void two(int); void two(char *); void d(int a, int b = 2); void r(int &); void cs(const char *); static void st(int); };
void k(int);
void w() {
  S s;
  s.k("a");
}
void w1() { S s; s.u(3); }
void w2() { S s; s.p(3); }
void w3() { S s; s.two(1.5, 2); }
void w4() { S s; U u; s.two(u); }
void w5() { S s; s.d(1, 2, 3); }
void w6() { S s; s.r(3); }
void w7() { S s; s.cs(3); }
void w8() { S *s = 0; s->two(); }
void w9() { k("a"); }
void w10() { S s; double d = 1; s.p(&d); }
void w11() { S s; s.k(nullptr); }
void w12() { S::st("a"); }
union UN { int a; float b; };
struct S5 { void m(UN u); };
void w13() { S5 s; s.m(3); }
