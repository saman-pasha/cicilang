int many(int (*f)(int, int, int)) { return f(1, 2, 3); }
int m4() { return many([](auto a) { return a; }); }
int m5() { int k = 1; return many([k](auto a, auto b, auto c) { return a; }); }
