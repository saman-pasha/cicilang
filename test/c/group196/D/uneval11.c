int g(int i, unsigned u) {
  int a = _Generic(i, int : (1 << 40), default : (1 << 41));
  int b = _Generic(i, long : (1 << 40), default : (i == i));
  int c = _Generic(u, int : (u < 0), default : 0);
  _Generic(i, int : i, default : 0);
  _Generic(i, int : i++, default : 0);
  return a + b + c;
}
