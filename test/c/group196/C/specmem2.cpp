// ... and what clang++ refuses of one
template <class T> struct A { int f(); static int k; A(); int m() const; };
template <> struct A<int> { int f(); static int k; A(int); int v; int c() const; struct N { int g(); }; };
namespace n { template <class T, int K> struct B; template <> struct B<char *, 3> { void f(); static long s; }; }
int A<int>::g() { return 1; }
int A<int>::f(int) { return 1; }
int A<int>::q = 1;
A<int>::A() {}
int A<char>::f() { return 1; }
int A<char>::k = 2;
A<char>::A() {}
template <> int A<char>::q = 2;
template <> int A<char>::g() { return 1; }
template <> int A<char>::f(int) { return 1; }
template <> A<char>::A(int) {}
template <> int A<char>::m() { return 1; }
template <> int A<int>::f() { return 1; }
template <> int A<int>::k = 3;
template <> A<int>::A(int) {}
A<int>::~A() {}
int A<int>::v = 3;
int A<int>::c() { return 1; }
long A<int>::k = 1;
int A<int>::N::h() { return 1; }
void n::B<char *, 3>::g() {}
namespace n { long B<char *, 3>::t = 2; }
int main() {}
