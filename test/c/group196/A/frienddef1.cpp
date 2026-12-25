// A friend that is only declared gives no default argument (1.6.218; [dcl.fct.default]/4)
struct S {
  friend int f1(S &, int z = 1);
  friend int f2(S &, int z = 1) { return z; }
  template <class T> friend int f3(T, int z = 1);
  friend int f4(int, int);
  friend void f5(int = 2);
};
int main() { return 0; }
