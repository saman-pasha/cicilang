struct N { N(double) = delete; N(int, int) {} N(char *); };
N g1() { return N(1.5); }
void f(N);
void k() { f(N(1.5));
  N a = N(2.5);
  N b(N(3.5));
  N c[2] = {N(1, 2), N(4.5)};
  N *p = new N(N(5.5));
  throw N{6.5}; }
N gg = N(7.5);
struct H { N n; H() : n(N(8.5)) {} };
