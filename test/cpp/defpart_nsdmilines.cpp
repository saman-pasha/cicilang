struct X { X() = delete; X(int) {} };
struct W {
  int a;
  X x{};
};
int main() { W w; (void)w; return 0; }
