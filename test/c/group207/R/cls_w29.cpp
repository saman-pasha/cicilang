union U { int a = 1;
  int b = 2;
  int c; int d = 4; };
union V { int a = 1; int b; V() : b(2) { } };
union W { int a; int b; W() : a(1), b(2) { } };
struct X { union { int a = 1;
    int b = 2; };
  union { int c; int d; };
  X() : c(1), d(2) { }
  X(int) : c(1) { } };
union Y { struct { int a = 1; int b = 2; }; int c; };
union Z { int a; int b; }; struct P { union { int x; int y; }; int z; };
int main() { Z u{.a = 1, .b = 2};
  Z v = {.b = 1};
  P p{.x = 1, .y = 2, .z = 3};
  P q{.x = 1, .z = 3}; }
