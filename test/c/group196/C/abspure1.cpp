struct A {
  virtual void f() = 0;
  virtual int g(int) const = 0;
  virtual ~A() = default;
  virtual void h() {}
};
struct B : A {
  void f() override {}
  virtual void operator+(int) = 0;
};
A a;
B b;
B bs[2];
void p(B x) {}
A q();
struct S { B m; };
int main() {
  B l;
  B *n = new B;
  A *m = new A();
}
template <class T> struct T1 {
  virtual T v() = 0;
  virtual operator bool() const = 0;
};
T1<int> t;
struct D : T1<char>, B {
  int g(int) const override { return 1; }
};
D d;
