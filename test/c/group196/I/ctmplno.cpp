#include <cstdio>
#include <cstdlib>
#include <vector.pl>
template <class T, int N = 2> struct st { vector<T> v; T a[N]; T f() { return a[0]; } };
template <class T> struct st<T, 9> { vector<T> v; int z; };
namespace n { template <class T> struct q { vector<T> v; int s() { return (int)len(v); } }; }
int f1() { st<int, 3, 4> s; return 0; }
int f2() { st<nosuch> s; return 0; }
int f3() { st<int> s; return s.g(); }
int main() { return 0; }
