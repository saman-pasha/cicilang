// ... and a block's: its using-declarations and directives, and a local class's members, whose functions are walked too
struct S { int x; }; typedef int T1;
int f(int p) {
  auto int a = 1;
  explicit int x;
  using N9::zz;
  using namespace nosuch2;
  using foo;
  struct L { static int s = 1; int k; };
  enum class E2 : float { A };
  namespace Q = nosuch3;
  return a + x;
}
int g(int p) {
  struct L2 { int operator+(int, int); };
  struct L3 { virtual int k();
    L3(L3 a);
    int m() { return nosuch2; } };
  L3 *q;
  return nosuch3;
}
