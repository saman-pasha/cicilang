struct P { int a[2]; int b; };
int f(int x, int y) {
  struct P p[1] = { x, y,
    x,
    y,
    x };
  struct P q = { x, y,
    x,
    y };
  return p[0].b + q.b;
}
int main(void) { return f(1, 2); }
