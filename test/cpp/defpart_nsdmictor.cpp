struct X { X() = delete; X(int) {} };
struct W {
  W() : a(1) {}
  int a;
  X x = X();
};
int main() { W w; (void)w; return 0; }
