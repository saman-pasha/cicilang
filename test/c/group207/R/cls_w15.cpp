struct A { explicit A() {} }; struct B { explicit B(int = 0) {} }; struct C { A a; int k; }; struct D { explicit D() = default; int z; };
void f(A); A g() { return {}; } 
int main() { A a = {};
  B b = {};
  A c{}; A d; A e = A();
  f({});
  C h = {{}, 1};
  C i = {};
  D j = {};
  A k[2] = {{}};
  A l[2] = {}; }
