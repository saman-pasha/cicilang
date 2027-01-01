struct D { int x; D() = default; }; struct E { int x; E(const E &) = default; }; struct F { int x; explicit F() = default; };
int main() { D d{1};
  D e{.x = 1};
  E f{1};
  F g{2};
  D h{}; F i{}; }
