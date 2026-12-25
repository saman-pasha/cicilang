#include <initializer_list>
int f() { auto l1 = [x(5)] { return x; }; auto l2 = [x{ 5 }] { return x; }; int i = 3; auto l3 = [&x(i)] { return ++x; }; auto l4 = [&y{ i }, k = 2, z(i + 1)]() mutable { y += k; return z++; }; l3(); return l1() + l2() + l4() + i; }
int main() { return f() == 10 + 4 + 6 ? 0 : 1; }
