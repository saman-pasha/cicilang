// ... and what clang++ refuses of one
template <class T> struct A { int f(); static int k; A(); int m() const; };
template <> struct A<int> { int f(); static int k; A(int); int v; int c() const; struct N { int g(); }; };
namespace n { template <class T, int K> struct B; template <> struct B<char *, 3> { void f(); static long s; }; }
template <> A<int>::A(int) {}
A<int>::~A() {}
int A<int>::v = 3;
int A<int>::c() { return 1; }
long A<int>::k = 1;
int A<int>::N::h() { return 1; }
void n::B<char *, 3>::g() {}
namespace n { long B<char *, 3>::t = 2; }
int main() {}
