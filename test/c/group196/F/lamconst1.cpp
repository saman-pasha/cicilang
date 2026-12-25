struct C { int v; int a[2]; C *p; mutable int mu; int go() const { auto l = [*this]() mutable { return ++v; }; return l(); }
  int g1() const { auto l = [*this]() mutable { v = 1; a[0] = 2; p->v = 3; mu = 4; this->v += 5; }; l(); return 0; }
  int g2() { auto l = [*this]() { v = 1; }; l(); return 0; }
  int g3() const { auto l = [this]() { v = 1; }; l(); return 0; }
  int g4() { auto l = [*this]() mutable { v = 1; nc(); return v; }; return l(); } void nc() {}
  int g5() const { auto l = [*this]() mutable { nc(); return v; }; return l(); }
  int g6() { auto l = [*this]() { nc(); return v; }; return l(); } };
int main() { return 0; }
