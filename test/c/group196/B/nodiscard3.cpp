struct [[nodiscard]] N { int v; N(int); ~N(); }; struct [[nodiscard]] P { int v; P(int); }; struct Q { int v; Q(int); }; struct [[nodiscard]] R { int v; };
struct T { int v; [[nodiscard]] T(int); T(char); };
P mk();
void m(Q q) {
  static_cast<P>(3);
  static_cast<Q>(3);
  static_cast<N>(3);
  static_cast<T>(3);
  (T)3;
  T(3);
  static_cast<P>(mk());
  P(mk());
  (P)mk();
}
Q mkq(); N mkn();
void m2() {
  static_cast<Q>(mkq());
  (Q)mkq();
  Q(mkq());
  static_cast<N>(mkn());
  (N)mkn();
  N(mkn());
  (N)4;
  N{5};
}
struct [[nodiscard]] U { int v; }; U mku();
void m3() {
  static_cast<U>(mku());
  (U)mku();
  U(mku());
  U{};
  U();
}
