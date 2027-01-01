#define AO(x) _Alignof(x)
#define ID(x) x
int f(int i) {
  int r = AO(i);
  r += ID(_Alignof(i));
  r += AO(i) + ID(_Alignof(i));
  r += _Alignof(i) + _Alignof(r);
  return r + _Alignof(i);
}
int g(int i) { return _Alignof(i); }
int h(int i) { return _Alignof(i) + _Alignof(i); }
#define A_ _Alignof
#define AO2(x) ID(AO(x))
#define AO3(x) (AO(x) + 1)
int k(int i) {
  int r = A_ i;
  r += AO2(i);
  r += AO3(i);
  r += ID(AO(i));
  r += ID(ID(_Alignof(i)));
  return r;
}
