struct S { int *p; S(int); S(const S &); ~S(); S &operator=(const S &); }; struct T { T(int, int); ~T(); };
int h(S v, const S &r, T t, S *q) {
  -v;
  +r;
  ~v;
  v++;
  --v;
  *v;
  v[1];
  v += 1;
  v %= v;
  return 0; }
