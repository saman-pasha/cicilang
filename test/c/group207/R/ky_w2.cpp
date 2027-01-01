#include <vector>
#include <ranges>
int all(std::vector<int> v) { return v.size(); }
int take(int v) { return v; }
struct drop { int k; };
int join = 4; int join;
int filter(int v);
template <class T> struct split { T t; }; template <class T> split<T> mk(T t) { return { t }; }
int reverse(int v) { return v; } int reverse(int w) { return w; }
int f1() { return all(1, 2); }
int f2() { return take("a"); }
int f3() { drop a; a = 5; a.j = 4; return ::drop{ 3 }.k + b; }
int f4() { join("a"); join.x = 3; }
int f5() { return filter(3) + filter; }
int f6() { split<int> a = 5; int *p = mk(3); return p; }
int main() { int take = 3; return take(3); }
