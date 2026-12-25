extern "C" int printf(const char *, ...);
struct P { int a, b; }; namespace cd { enum CD { P1, P2 }; struct Q { int a, b, c; }; }
template <class T> int f() { T a[] = {1, 2, 3, 4}; return sizeof a / sizeof a[0]; }
template <class T> int g() { cd::CD l[] = { cd::P1, cd::P2 }; cd::Q q[] = {1, 2, 3, 4}; return sizeof l / sizeof l[0] * 10 + sizeof q / sizeof q[0]; }
cd::Q q[] = {1, 2, 3, 4, 5, 6, 7}; cd::CD l[] = { cd::P1, cd::P2, cd::P1 };
template <class T> struct C { static int n() { static const typename T::type a[] = {1, 2, 3, 4}; return sizeof a / sizeof a[0]; } };
struct X { typedef P type; }; struct Y { typedef int type; };
int main() { cd::CD m[] = { cd::P1, cd::P2 }; printf("%d %d %d %d %d %d %d %d\n", f<P>(), f<int>(), g<int>(), (int)(sizeof q / sizeof *q), (int)(sizeof l / sizeof *l), C<X>::n(), C<Y>::n(), (int)(sizeof m / sizeof *m)); return 0; }
