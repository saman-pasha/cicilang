struct K { int a; long b; }; struct D { char c; K k; int x[2]; }; int f(K); double d; int n;
int main() {
  K z = {.a = 3000000000, .b = 1};
  K y = {.a = 2.5};
  K x{.a = d};
  K w = {.b = 2.5};
  D v = {.c = 300, .k = {.a = 1.5}, .x = {1, 2.5}};
  f({.a = 1.5, .b = 2});
  f(K{.a = n + 0.5});
  D u = {.k = {1, 2.5}};
  static K s = {.a = 1.5};
  const K t = {.a = 7, .b = 7u};
  D r = {.c = n};
  return 0; }
K g = {.a = 1.5};
D h = {.x = {2.5}};
