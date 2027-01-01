// a capture's initializer with no `=' has one value
int f() { auto l4 = [x(5, 6)] { return 0; }; return 0; }
int g() { auto l5 = [x{ }] { return 0; }; return 0; }
int h() { auto l6 = [x{ 1, 2 }, y(3)] { return y; }; return 0; }
int k() { int i = 1; auto l7 = [&x(i, i)] { return 0; }; return i; }
int p() { int i = 0; auto l9 = [z(5), &w{ i }] { return 0; }; return l9() }
