int g(int a) {
  switch (a) {
  case 1 @: return 1;
  case @: return 2;
  default @: return 3;
  }
  int y = a ? 1 @ : 2;
  a = a ? 1 @ : 2;
  y += @;
  return u;
}
int h(void) { return w; }
int a[3] = { 1, 2 @ };
struct p { int x, y[2]; };
int c[] = { 1 @ };
int d = sizeof(a) + u1;
int f2(void) {
  int t[] = { 1, @ 2 };
  int v[2] = { [1 @] = 2 };
  struct p q = { .x = @, .y = { 1 } };
  return t[0] + v[0] + q.x + u2;
}
int g2(void) { return u3; }
