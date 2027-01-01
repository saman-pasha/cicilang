struct S { int v; }; struct T { int w; }; struct U { int w; operator S() const { return S{w}; } };
void f(S &s);
void (*fp)(S &) = f; T mt(); U mu(); struct H { void m(S &); };
void g(H h, T t) {
  fp(T());
  fp(mt());
  fp(mu());
  fp(t);
  f(mt());
  h.m(mt());
  S &a = mt();
  S &b = mu();
  S &c = t;
  (void)static_cast<S &>(mt());
  auto l = [](S &) {}; l(mt());
}
S &r(int k) { if (k) return mt(); return mu(); }
