#include <vector.pl>
#include <stdio.h>
inline int cnt(int x) { static vector<int> v; push(v, x); return (int)len(v); }
template <class T> int tcnt(T x) { static vector<T> v[2]; push(v[1], x); return (int)len(v[1]); }
struct K { int go(int x) { static vector<int> v = [int; 1, 2]; push(v, x); return (int)len(v); } };
int other();
