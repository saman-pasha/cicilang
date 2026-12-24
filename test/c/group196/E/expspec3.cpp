extern "C" int printf(const char *, ...);
template <class T> struct V { int a() { return 5; } };
template <> struct V<int> { V(); ~V(); V(int); int a(); int a(int) const; static int s; int n; struct In { int k(); }; };
int V<int>::a() { return 55; }
int V<int>::a(int x) const { return x + n; }
int V<int>::s = 56;
V<int>::V() : n(1) {}
V<int>::V(int k) : n(k) {}
V<int>::~V() { printf("~V "); }
int V<int>::In::k() { return 9; }
int main() { V<int> v, u(7); V<char> w; V<int>::In i; printf("%d %d %d %d %d %d\n", v.a(), v.a(3), u.a(3), w.a(), V<int>::s, i.k()); }
