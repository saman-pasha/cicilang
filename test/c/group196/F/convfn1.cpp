struct A { operator int *(); operator double *() const; };
struct B { operator A(); };
auto lam = [](int x) { return x; };
int k = 3;
int f(A a, B b) {
  int x = a;
  int y = lam;
  int z = b;
  auto cap = [&] { return k + x; };
  int w = cap;
  return x + y + z + w; }
