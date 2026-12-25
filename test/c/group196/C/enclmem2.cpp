// 1.6.214: ... evaluated it has no object still, and a member function has none in an unevaluated operand either
struct P {
  int k; int m();
  struct N {
    int f() { return sizeof(k) + k; }
    int g() { return sizeof(m()); }
  };
};
int main() { return 0; }
