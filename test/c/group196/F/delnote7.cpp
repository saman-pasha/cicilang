struct D { D() {} ~D() = delete; };
struct E { int k; D d; };
struct F : E { };
D md();
int f(E *e) { delete e; return 0; }
int main() {
  static E e;
  F *p = new F[2];
  md();
  return 0;
}
