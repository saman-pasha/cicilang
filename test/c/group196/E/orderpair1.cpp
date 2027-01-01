template <class A, class B> struct Pair { A first{}; B second{}; };
template <class T, class U> int ord(Pair<T, U>) { return 5; } template <class T> int ord(Pair<T, T>) { return 6; }
template <class T, class U> int o2(T, U) { return 1; } template <class T> int o2(T, T) { return 2; }
template <class T, class U> int o3(Pair<T, U> *) { return 1; } template <class T> int o3(Pair<T, T> *) { return 2; }
template <class T> int o4(Pair<T, T>) { return 6; } template <class T, class U> int o4(Pair<T, U>) { return 5; } 
int main() { Pair<int, int> p; return ord(p) * 1000 + o2(1, 2) * 100 + o3(&p) * 10 + o4(p) == 6226 ? ord(Pair<int, char>()) : 0; }
template <class T, class U> int o5(T (*)(U)) { return 1; } template <class T> int o5(T (*)(T)) { return 2; } template <class T, class U> int o6(T (*)[2], U *) { return 1; } template <class T> int o6(T (*)[2], T *) { return 2; }
template <class T, class U> struct Q { static int v() { return 1; } }; template <class T> struct Q<T, T> { static int v() { return 2; } }; template <class T, class U> struct Q<Pair<T, U>, U> { static int v() { return 3; } }; template <class T> struct Q<Pair<T, T>, T> { static int v() { return 4; } };
int ff(int) { return 1; } long fl(int) { return 2; } int more() { int a[1][2]; int k = 0; return o5(ff) * 1000 + o5(fl) * 100 + o6(a, &k) * 10 + Q<int, int>::v() + Q<Pair<int, char>, char>::v() + Q<Pair<int, int>, int>::v() * 10000; }
#include <stdio.h>
struct Pr { Pr() { printf("%d\n", more()); } } pr;
