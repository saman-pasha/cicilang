struct S { S(const char *) {} S(long) {} }; struct U { U &operator=(S x) { return *this; } U() = default; U(const char *c) {} };
struct V { V &operator=(S x) { return *this; } V() { } V(const char *c) {} ~V() { } }; struct W { W &operator=(S x) { return *this; } W &operator=(const W &); W() { } W(const char *c) {} };
struct X { X &operator=(S x) { return *this; } X &operator=(const char *) { return *this; } X() { } X(const char *c) {} }; struct Y { Y &operator=(S x) { return *this; } Y() { } explicit Y(const char *c) {} };
struct Z { Z() { } Z(const char *c) {} }; struct K { K &operator=(S) { return *this; } K &operator=(Z) { return *this; } };
int main() { U x;
  x = "m";
  V v; v = "m";
  W w; w = "m";
  X y; y = "m";
  Y z; z = "m";
  Z a; a = "m";
  K k; k = "m";
  x = S("m"); x = 3L; x = U("m"); x = x; }
