#include <cstdio>
#include <cstdlib>
#include <vector.pl>
template <class T, int N = 2> struct st { vector<T> v; T a[N]; T f() { return a[0]; } };
template <class T> struct two { vector<T> v; int f(); };
template <class A, class B> struct pr { vector<A> v; vector<B> w; };
template <class A> struct pr<A, int> { vector<A> v; };
template <class B> struct pr<int, B> { vector<B> v; };
template <class T> int two<T *>::f() { return 1; }
namespace n { template <class T> struct st { vector<T> v; }; }
int f1() { st<int, 3, 4> s; return 0; }
int f2() { st<nosuch> s; return 0; }
int f3() { st<int> s; return s.g(); }
int f4() { pr<int, int> p; return 0; }
int main() { return 0; }
