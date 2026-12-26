int f(int &&, int); int f(const int &, long);
struct M { int f(int &&, int); int f(const int &, long); };
struct K { K(int &&, int); K(const int &, long); };
void t(M m) {
  f(1, 2L);
  m.f(1, 2L);
  K k(1, 2L);
}
