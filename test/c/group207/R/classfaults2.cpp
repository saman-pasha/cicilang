// REFERENCE MEMBERS WHOSE INITIALIZERS BIND NOTHING, BESIDE BODIES WITH ERRORS (1.6.219)
struct A {
  int f() { return zz; }
  A &r = 5;
  int &q = 5;
  const int a[2] = {1, 2, 3};
  int g() { return yy; }
};
struct A1 {
  int f() { return zz; }
  int h(int k = "a") { return ww; }
  int g() { return yy; }
};
