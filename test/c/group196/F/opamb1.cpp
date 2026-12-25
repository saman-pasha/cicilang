struct B { operator char(); operator int(); };
struct C { operator float(); operator double(); };
struct D { operator int(); operator int *(); };
void f(B b, C c, D d, int n) {
  b + 1;
  -c;
  n += b;
  n * c;
  b == c;
  ~b;
  d + 1;
}
