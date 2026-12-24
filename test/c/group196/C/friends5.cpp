// what the rule of a hidden friend that no argument's class finds leaves alone: a local, a block's declaration, a template, a
// member and a library's function of the friend's name, and a call in an unevaluated operand (1.6.196)
#include <utility>
#include <algorithm>
struct A { int k; friend int one(const A &a) { return a.k; } friend int two(const A &a) { return a.k; } friend int three(const A &a) { return a.k; } friend void swap(A &a, A &b) { int t = a.k; a.k = b.k; b.k = t; }
    friend int four(const A &a) { return a.k; } friend int five(const A &a) { return a.k; } friend int max(const A &a, const A &b) { return a.k > b.k ? a.k : b.k; } friend int six(const A &a) { return a.k; } };
int g1() { auto one = [](int n) { return n + 1; }; return one(5); }
int g2() { int two(int); return two(5); }
template <class T> int three(T t) { return (int)t + 3; }
int g3() { return three(5); }
int g4() { int i = 1, j = 2; using std::swap; swap(i, j); return i; }
struct M { int four(int n) { return n; } int (*five)(int); int go() { return four(5) + five(5); } };
struct N : M { int go2() { return four(6); } };
using std::max;
int g5() { return max(3, 4); }
template <class T> auto has(T t) -> decltype(six(t), 1) { return 1; }
char has(...) { return 'n'; }
int g6() { return has(5) + has(A{6}); }
int main() { A a{1}; return one(a) + max(a, a); }
