// a block's assertions, enumerators and designators (1.6.196)
int main(void) {
  _Static_assert(rr, "");
  enum { P = pp, Q = P };
  _Static_assert(Q == 0 && rr, "");
  int u[3] = { [yy] = 1 };
  int w = 1;
  int v[3] = { [w] = 1 };
  static int z[3] = { [1] = 1, [w] = 2 };
  return Q; }
