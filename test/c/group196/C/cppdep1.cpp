[[deprecated]] int f1(int a);
[[deprecated("use g2")]] int f2(int a);
__attribute__((deprecated("m3"))) int f3(int a);
namespace n { [[deprecated("nn")]] int f4(int a); }
template <class T> [[deprecated("t")]] T f5(T a) { return a; }
int use(void) {
  int r = f1(1);
  r += f2(2);
  r += f3(3);
  r += n::f4(4);
  r += f5(5);
  int (*p)(int) = f1;
  return r + p(1);
}
