struct S { int v; }; const S cs{1}; const int ci = 1;
void (*fp)(int &); void (*fs)(S &); struct P { void (*m)(int &); void (*n)(S &); }; typedef void (*TF)(S &);
void (S::*mp)(int &); void (&rf)(S &) = *fs;
void g(P p, TF tf, S s) {
  fp(3);
  fp(ci);
  fp(s);
  fs(cs);
  fs(S{1});
  p.m(3);
  p.n(cs);
  tf(cs);
  (s.*mp)(3);
  rf(cs);
  (*fp)(3);
  auto l = [](int &) {}; l(3); l(ci);
  auto l2 = [](S &) {}; l2(cs);
  l2(S{1});
}
