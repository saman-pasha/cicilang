template <int N> struct T {
  int b;
  alignas(N) int a;
};
T<4> ok;
int f() { return 0; }
T<5> x;
