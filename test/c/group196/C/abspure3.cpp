struct A {
  virtual void f() = 0;
};
A as[2];
void g() {
  A bs[2];
  static A cs[3];
}
