// members declared by a typedef of a function type (1.6.152; [dcl.fct]/6, /10): `F m;' is a member function, its typedef's
// const and ref-qualifier its own, an alias's too, `using H = int() const &;', and a static one; they were data members
extern "C" int printf(const char *, ...);
typedef int F() const;
typedef int G(int);
using H = int() const &;
struct S {
  int v;
  F m;
  G add;
  H h;
  static G twice;
};
int S::m() const { return v * 2; }
int S::add(int x) { return v + x; }
int S::h() const & { return v + 100; }
int S::twice(int x) { return x * 2; }
int main() {
  S s{5}; const S &c = s;
  printf("%d %d %d %d %d %d\n", s.m(), s.add(3), s.h(), S::twice(4), c.m(), (int)sizeof(S));
  return 0;
}
