extern "C" int printf(const char *, ...);
template<class A, class B> struct Pr { A a; B b; }; template<class T, int N> struct Ar { T d[N]; }; typedef int INT; struct S { typedef long L; };
template<class T, class U> int po(T, U) { return 5; } template<class T> int po(T, T) { return 6; } template<class T> int po(T, int) { return 7; } template<class U> int po(double, U) { return 8; } int po(double, int) { return 9; }
template<class T, class U> int pa(Pr<T, U>) { return 1; } template<class T> int pa(Pr<T, int>) { return 2; } template<class T> int pa(Pr<const char *, T>) { return 3; }
template<class T, int N> int ar(Ar<T, N>) { return 1; } template<class T> int ar(Ar<T, 3>) { return 2; } template<int N> int ar(Ar<char, N>) { return 3; }
template<class T, class U> int pt(T, U *) { return 1; } template<class T> int pt(T, int *) { return 2; } template<class T> int pt(T, const int *) { return 3; } template<class T> int pt(T, void *) { return 4; }
template<class R, class A> int fn(R (*)(A)) { return 1; } template<class A> int fn(int (*)(A)) { return 2; } template<class R> int fn(R (*)(char)) { return 3; }
template<class T, class U> int rf(const T &, const U &) { return 1; } template<class T> int rf(const T &, const INT &) { return 2; } template<class T> int rf(T, S::L) { return 3; }
template<class T, int N> int bd(T (&)[N]) { return 1; } template<class T> int bd(T (&)[4]) { return 2; } template<int N> int bd(char (&)[N]) { return 3; }
template<class T> int lo(int, T) { return 1; } template<class T, class U> int lo(T, U) { return 2; } template<class T, class... U> int lo(T, U...) { return 3; } template<class T> int lo(T *, long) { return 4; }
struct M { template<class T, class U> int m(T, U) { return 1; } template<class T> int m(T, int) { return 2; } template<class T, class U> M(T, U) : k(1) {} template<class T> M(T, char) : k(2) {} int k; template<class T, class U> static int s(T, U) { return 1; } template<class U> static int s(char, U) { return 2; } };
int f1(int) { return 1; } double f3(char) { return 1; } double f4(int) { return 1; } int main() { int k = 0; const int ck = 0; char c = 'c'; float a4[4], a5[5]; char c5[5];
  printf("%d %d %d %d %d\n", po('a', 3), po(2.0, 'c'), po(2.0, 3), po('a', 'b'), po('a', 2.0)); printf("%d %d %d\n", pa(Pr<char, char>{}), pa(Pr<char, int>{}), pa(Pr<const char *, long>{})); printf("%d %d %d\n", ar(Ar<int, 2>{}), ar(Ar<int, 3>{}), ar(Ar<char, 5>{}));
  printf("%d %d %d %d\n", pt(1, &c), pt(1, &k), pt(1, &ck), pt(1, (void *)&k)); printf("%d %d %d\n", fn(f4), fn(f1), fn(f3)); printf("%d %d %d\n", rf(1, 'a'), rf('a', 1), rf(1, 1L)); printf("%d %d %d\n", bd(a5), bd(a4), bd(c5)); printf("%d %d %d %d\n", lo(1, 2), lo('a', 2), lo('a', 2, 3), lo(&k, 3L));
  M m(1, 2), n(1, 'c'); printf("%d %d %d %d %d %d\n", m.m(1, 'a'), m.m('a', 1), m.k, n.k, M::s(1, 2), M::s('a', 2)); }
