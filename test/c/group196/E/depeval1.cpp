struct [[deprecated]] S { int a; }; enum [[deprecated("e")]] E { A, B };
[[deprecated]] int f(int); [[deprecated]] S mk();
int u() {
  E x = B;
  S s = mk();
  int k = (E)f(1) + sizeof(S);
  typedef int TB [[deprecated("tb")]];
  TB y = f(2);
  struct [[deprecated("in")]] L { int q; };
  L l{f(3)};
  for (S t = mk(); k < A; k++) f(t.a);
  return y + l.q + s.a + x;
}
E x = B;
S s = mk();
int k = (E)f(1) + sizeof(S);
template <class T> int pk(T) { return 1; }
template <> int pk(E) { return (E)1; }
