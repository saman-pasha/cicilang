// the words of a statement expression in an association that is not chosen (1.6.214)
int f(int i) {
  int r = _Generic(i, int : 1, default : ({ i == 1; i; }));
  r += _Generic(i, int : 1, default : ({ i + 1; }));
  r += _Generic(i, int : 1, default : ({ if (i) { i == 2; } i; }));
  return r;
}
