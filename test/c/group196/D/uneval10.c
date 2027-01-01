int f(int);
int g(int i) {
  int a = _Generic(i, int : i = i++, default : 0);
  int b = _Generic(i++, int : 1, default : 0);
  int c = _Generic(i = 2, int : i, default : i = i++);
  int d = _Generic((f(1), i), int : 1, default : 0);
  int e = _Generic(i, int : 1, long : (1, 2));
  return a + b + c + d + e;
}
