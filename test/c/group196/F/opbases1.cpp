struct B1 { int x; bool operator==(const B1 &) const; int operator+(int); int operator-(int); };
struct B2 { int y; bool operator==(const B2 &) const; int operator+(int); int operator()(int); int operator[](int); };
struct B3 { int y; int operator()(int); int operator[](int); void operator++(); };
struct D : B1, B2, B3 { int a; };
int f(D d, D e) {
  d - 1;
  d == e;
  d + 1;
  d(1);
  d[1];
  ++d;
  return 0;
}
