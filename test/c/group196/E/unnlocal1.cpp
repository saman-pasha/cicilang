struct T { T(int); };
void f() {
  const struct { int a; } y;
  union { int b; } u;
  int *p = u;
  class { public: int k; int m() { return k; } } c;
  int *q = c;
  struct { T t; int z; } d;
}
int main() { return 0; }
