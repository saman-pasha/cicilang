int gl; int fn(int); int (*pf)(int); struct s { int a, *b; int (*op)(int); } st;
int f(int k, struct s *p) { k(1); gl(2); 3(4); (k + 1)(2); st.a(1);
  p->b(3); p->b[1](2); fn(1)(2); pf(1)(2);
  return fn(k(1)) +
    p->a(1) + (k)(3) + ((int) k)(4) + "abc"(1) + k
    (5);
}
