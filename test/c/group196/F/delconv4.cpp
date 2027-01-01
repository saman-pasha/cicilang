struct N { N(double) = delete; N(int, int) {} N(char *) {} };
struct T { template <class X> T(X) = delete; T(int, int) {} };
void k(double d) {
  (void) N(1.5);
  (void) (N) 1.5;
  (void) static_cast<N>(d);
  (void) N{1.5};
  N *p = new N(1.5);
  (void) T(d);
  (void) (T) 1;
  N a(d);
  N b{d};
  N c = N(d);
  const N &w = 1.5;
  N &&x = d;
}
