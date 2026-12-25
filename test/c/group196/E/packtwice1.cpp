template <class... As> int c1(int (*f)(As...), As... as) { return f(as...); } int a(int x, long y) { return x + y; } int b(int &x) { return x; }
template <class T, class... As> int c2(T (*f)(As...), As... as) { return f(as...); }
int main() { int o = 1; c1(a, 1, 2L); c1(a, 1, 2); c1(b, o); c2(a, 1, 'c'); c1(a, 1); return 0; }
