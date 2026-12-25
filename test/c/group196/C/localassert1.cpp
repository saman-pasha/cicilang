// 1.6.214: a local class's false assertions are said where it stands, whatever its function's later statements are, once
int f1() {
  struct L {
    static_assert(sizeof(int) == 25);
    int q;
    static_assert(sizeof(int) == 26);
  };
  int *p = 3;
  return 0;
}
auto f2() {
  struct L {
    static_assert(sizeof(int) == 27);
    int q;
  };
  return L();
}
int main() {
  auto g = [] {
    struct L {
      static_assert(sizeof(int) == 28);
      int q;
    };
    return L();
  };
  auto x = f2();
  int *p = 4;
  return g().q + x.q;
}
