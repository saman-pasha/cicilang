struct Fo { int a; };
void h(int *); void g(struct Fo); void k(int);
int i;
void f(struct Fo p) {
  h(p);
  g(i);
  k(p);
  typeof(i) n = 2;
  g(n);
}
