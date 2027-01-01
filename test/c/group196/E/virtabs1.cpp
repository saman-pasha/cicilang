struct A { virtual void f(int) = 0; virtual int g() const = 0; };
struct B : A { void f(char) {} int g() const { return 1; } };
struct C : A { void f(int) {} int g() { return 1; } };
struct D : A { void f(int) {} int g() const { return 1; } };
struct X { virtual void x(); }; struct E : X, A { void f(long) {} int g() const { return 2; } };
struct F : X, A { void f(int) {} int g() const { return 2; } };
int main() { D d; F f;
  B b;
  C c;
  E e;
  A *p = &d; return p->g() + f.g(); }
