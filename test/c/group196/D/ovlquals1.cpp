extern "C" int printf(const char *, ...);
// overloads over qualifiers, references, pointers to members, arrays, enums, bit-fields, volatile
int k(volatile int *) { return 1; } int k(const volatile int *) { return 2; } int k(int *) { return 3; } int k(const int *) { return 4; }
int r(int &) { return 1; } int r(const int &) { return 2; } int r(volatile int &) { return 3; } int r(const volatile int &) { return 4; }
int p(int *const *) { return 1; } int p(const int *const *) { return 2; } int p(int **) { return 3; }
int v(void *) { return 1; } int v(const void *) { return 2; } int v(bool) { return 3; } int v(...) { return 4; }
struct S { int a; volatile int b; const int c; int f(int) { return 1; } int f(long) const { return 2; } int f(double) volatile { return 3; } int g() & { return 1; } int g() const & { return 2; } int g() && { return 3; } int g() const && { return 4; } };
int m(int S::*) { return 1; } int m(const int S::*) { return 2; } int m(volatile int S::*) { return 3; }
enum E : unsigned char { e1 = 200 }; enum F { f1 = -1 }; enum class G { g1 }; int n(unsigned char) { return 1; } int n(int) { return 2; } int n(unsigned) { return 3; } int n(long) { return 4; }
template <class T> int t(T) { return 1; } template <class T> int t(T *) { return 2; } template <class T> int t(const T *) { return 3; } template <class T, int N> int t(T (&)[N]) { return 4 + N; } template <class T> int u(T &&) { return 1; } template <class T> int u(T &) { return 2; } template <class T> int u(const T &) { return 3; }
S mk() { return { 1, 2, 3 }; } const S mkc() { return { 1, 2, 3 }; }
int main() {
  int i = 0; const int ci = 1; volatile int vi = 2; const volatile int cvi = 3; int *pi = &i; const int *pci = &ci; printf("%d%d%d%d\n", k(&i), k(&ci), k(&vi), k(&cvi)); printf("%d%d%d%d\n", r(i), r(ci), r(vi), r(cvi));
  printf("%d%d\n", p(&pi), p(&pci)); printf("%d%d%d%d%d%d\n", v(&i), v(&ci), v(i), v("a"), v(1.5), v(pi)); S s = { 1, 2, 3 }; const S cs = { 4, 5, 6 }; volatile S *vs = &s; const volatile S *cvs = &cs;
  printf("%d%d%d%d%d%d\n", k(&s.a), k(&s.b), k(&s.c), k(&cs.a), k(&cs.b), k(&cs.c)); printf("%d%d%d%d\n", k(&vs->a), k(&cvs->a), k(&vs->c), r(vs->a)); printf("%d\n", cs.f(1L)); printf("%d%d%d%d%d\n", s.g(), cs.g(), mk().g(), mkc().g(), static_cast<S &&>(s).g());
  printf("%d%d%d\n", m(&S::a), m(&S::c), m(&S::b)); printf("%d%d%d%d%d%d\n", n(e1), n(f1), n('a'), n(1u), n((short) 1), n(true)); int ar[3]; const int car[2] = { 1, 2 }; printf("%d%d%d%d%d%d\n", t(i), t(pi), t(pci), 1, 2, 3); printf("%d%d%d%d%d\n", u(i), u(ci), u(1), u(mk()), u(mkc()));
  int S::*pm = &S::a; const S *ps = &cs; printf("%d%d%d\n", k(&(s.*pm)), k(&(cs.*pm)), k(&(ps->*pm))); int (S::*pf)(int) = &S::f; int (S::*pf2)(long) const = &S::f; printf("%d%d\n", (s.*pf)(1), (ps->*pf2)(1)); return 0; }
