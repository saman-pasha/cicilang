// A default argument's braces round a scalar's one item are said at the parameter, once, as a call's are at the call (1.6.218); a template parameter's type, a record's and an empty list say
// none
int f(int a, int c = {7}) { return a + c; }
struct P { int a, b; }; enum E { e1 }; typedef int T;
struct S { int m(int a = {3}); S(int x = {5}) {} };
template <class T> int h(T t = {7}) { return t; }
template <class X> struct U { int m(int a = {3}, X x = {}) { return a; } };
int k1(P p = {1}, int z = {}, const char *s = {"a"}, E e = {e1}, T t = {4}, double d = {1}, const int &r = {2});
int l1(int a = {1 + 2}, int b = 3), l2(bool b = {true});
int main() { return h<int>() + f(1) + U<int>().m(); }
