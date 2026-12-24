#define D [[deprecated]]
D int old = 1; D int of(int); D int of2(int); namespace n { D int nf(int); D int nh(int); int nh(long); }
struct S { D int g(int); int g(long); D int h(int); D static int s(int); D S(int); S(long); S(); D int operator+(int); D int operator()(int); D int operator[](int); D operator int(); int in(); };
struct E { D E(int); };
template <class T> D T tf(T t); D int ov(int); int ov(long);
int S::in() { return h(old) + s(old) + g(old); }
void f(S *s, S o) {
  of(old);
  n::nf(old);
  n::nh(old);
  s->g(old);
  s->h(old);
  S::s(old);
  s->s(old);
  (void)S(old);
  S t(old);
  (void)(o + old);
  (of)(old);
  tf(old);
  tf<int>(old);
  ov(old);
  ::of(old);
  using n::nf; nf(old);
  delete new S(old);
  E e(old);
  (void)E(old);
  E e2{old};
  E e3 = old;
  of(of2(old));
  (*&of)(old);
  int z = of(old) + old;
}
int f3(int k) {
  of(old);
  k = of(old);
  of(old) + of(old) * old;
  do { k = 1; } while (old);
  k = sizeof(old);
label:
  old = 3;
lab2: old = 3;
  if (k) of(old); else of(old);
  return of(old);
}
