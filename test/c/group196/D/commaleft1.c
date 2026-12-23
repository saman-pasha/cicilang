int g(int a, int b, int c) {
  c = 400, (a < b) != 2, a;
  c = 1, a == b, b;
  return (c = 400, a < b, a);
}
int h(int a, int b, int c) {
  (c = 1, a + 1, b);
  for (c = 0, a < b, a; c < 3; c++, a == b, b) ;
  return c++, a, b;
}
