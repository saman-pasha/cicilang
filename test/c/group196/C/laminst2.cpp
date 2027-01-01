auto c = [](auto k) { int *p = k; };
struct S { void f() { auto d = [](auto k) { int *p = k; }; d(2.5); } };
template <class T> void g(T t) { auto e = [t](auto k) { int *p = k; }; e(t); }
int main() { c(3); S().f(); g(4L); }
