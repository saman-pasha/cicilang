template <int N> struct U {
  int a __attribute__((aligned(N)));
};
U<8> u;
U<7> z;
