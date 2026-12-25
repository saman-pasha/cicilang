struct D { D() {} ~D() = delete; };
struct E { D d; };
struct F { E e; F() {} };
struct G : D {
  int k;
  G() : k(1) {}
};
int main() { return 0; }
