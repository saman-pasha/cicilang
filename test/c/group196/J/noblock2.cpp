// ... and what stands in a block beside them (1.6.218): a type by its path, a pointer to member, a namespace's alias, a using-directive, a label by an access word's place
extern "C" int printf(const char *, ...);
struct S { struct Q { int a; }; int k; static int s; int m() { return k; } typedef int I; }; int S::s = 4; namespace N { int v = 5; struct R { int r; }; } template <class T> struct B { static T s; }; template <class T> T B<T>::s = 7;
int main() {
  S::Q q{1}; S::Q *p = &q; const S::Q &r = q; ::S o{{}, 2}; int S::*pk = &S::k; int (S::*pm)() = &S::m; S::I i = 3; typename S::I j = 4;
  S::s = 5; N::v += 1; namespace M = N; using namespace M; N::R z{8}; B<int>::s++; static S::I u = 9;
  typedef S::Q TQ; TQ w{6}; auto l = [&] { S::Q b{3}; return b.a + w.a; };
  printf("%d %d %d %d %d %d %d %d %d %d %d %d\n", q.a, p->a, r.a, o.*pk, (o.*pm)(), i, j, S::s, v, z.r, B<int>::s, l() + u); return 0; }
