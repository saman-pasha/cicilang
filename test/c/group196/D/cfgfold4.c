int g(int i) {
  int a = 2.0 > 1.0 || (i = i++);
  int b = 2.0 < 1.0 && (i = i++);
  int c = (1.0 == 1.0) || (i = i++);
  int d = 1.5 + 1 > 2 || (i = i++);
  int e = 1.0 && (i = i++);
  return a + b + c + d + e;
}
