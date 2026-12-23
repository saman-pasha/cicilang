// each statement's own error in a C++ function (1.6.196)
struct A { A(int); int v; int get() const; private: int p; };
struct B { B() = delete; };
int f(int);
int g(int, int);
int g(int, int, int);
int main() {
  A a;
  a.v = 1;
  int q = a.nope;
  a.get(1);
  const int c = 5;
  c = 6;
  g(1);
  int r = g(1, 2) + nosuch;
  r = zz;
  while (nn) { yy(); }
  for (int i = 0; i < ii; i++) { r = jj; }
  a.set(2);
  f(1, 2);
  f("x");
  switch (ss) { case 1: r = tt; }
  if (int k = uu) r = k;
  return a;
}
int l() { int i = "s"; i = "t"; int *p = 1; p = i; return p; }
