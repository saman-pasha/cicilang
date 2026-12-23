// overloads: an array beside `char *' and `const char *', member templates beside plain members and beside each other, two hidden friends of one name (1.6.196)
#include <cstdio>
struct S {
  int a(const char *) { return 5; } int a(char *) { return 6; } int b(void *) { return 1; } int b(const int *) { return 2; } int b(int *) { return 3; }
  template <class T> int m(T) { return 1; } template <class T> int m(T *) { return 2; } int m(int) { return 9; }
  template <class T> int k(T) { return 1; } template <class T> int k(T *) { return 2; } template <class T> int k(const T *) { return 3; }
  template <class T> int q(T) { return 1; } int q(int) { return 9; } int q(double) { return 8; }
  template <class T> int r(T) const { return 1; } int r(long) const { return 7; } template <class T> static int s(T) { return 1; } static int s(int) { return 9; }
  template <class T> int w(T, int) { return 1; } int w(long, long) { return 7; } template <class T> int operator+(T) { return 1; } int operator+(int) { return 9; } int operator[](char *) { return 4; } int operator[](const char *) { return 5; }
  int inner() { char c[3] = "ab"; return a(c) * 10 + m('x'); }
  friend int fr(S &) { return 1; } friend int fr(const S *) { return 2; } friend int fr(int, S &) { return 3; } friend int one(S &) { return 6; }
};
struct T2 { friend int fr(T2 &) { return 4; } friend int one(T2 &) { return 7; } };
int fa(const char *) { return 5; } int fa(char *) { return 6; } int fb(void *) { return 1; } int fb(int *) { return 3; } int fc(const int (&)[3]) { return 1; } int fc(int) { return 2; }
int main() {
  S s; const S cs = s; char buf[2] = "x"; const char cb[2] = "y"; char *p = buf; int n[3] = { 1, 2, 3 }; const int cn[2] = { 1, 2 }; short h = 1;
  std::printf("%d %d %d %d %d %d\n", s.a(buf), s.a(p), s.a(cb), s.a("z"), s.b(n), s.b(cn));
  std::printf("%d %d %d %d %d %d\n", fa(buf), fa(p), fa(cb), fa("z"), fb(n), fc(n));
  std::printf("%d %d %d %d %d\n", s.m('x'), s.m(&s), s.m(1), s.m(buf), s.m(h));
  std::printf("%d %d %d %d\n", s.k('x'), s.k(&s), s.k(&cs), s.k("z"));
  std::printf("%d %d %d %d %d\n", s.q('x'), s.q(1), s.q(1.5), s.q(1.5f), s.q(1L));
  std::printf("%d %d %d %d %d\n", cs.r(1), cs.r(1L), S::s('x'), S::s(1), s.w(1L, 2));
  std::printf("%d %d %d %d %d\n", s + 'x', s + 1, s[buf], s["z"], s.inner());
  T2 t; std::printf("%d %d %d %d %d %d\n", fr(s), fr(&s), fr(1, s), fr(t), one(s), one(t));
  { struct stat { int k; }; stat stat = { 3 }; std::printf("%d %d %d\n", fr(s), stat.k, (int)sizeof(struct stat)); }
  return 0;
}
