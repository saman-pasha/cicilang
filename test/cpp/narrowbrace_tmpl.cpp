template <class T> struct W {
  T v;
  W(double d) : v{d} {}
};
int main() { W<int> w(1.5); return w.v; }
