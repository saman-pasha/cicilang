struct Shp {
  struct A { virtual void f() = 0; };
  struct B {
    A a;
  };
};
int main() { }
