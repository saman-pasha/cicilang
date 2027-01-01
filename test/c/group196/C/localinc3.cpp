struct Q;
void f() {
  struct M {
    Q l;
  };
  struct A { virtual void g() = 0; };
  struct B { A a; };
}
int main() {}
