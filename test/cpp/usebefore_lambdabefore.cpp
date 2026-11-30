int f() { auto l = [](int x) { return later(x); }; return l(1); }
int later(int x) { return x + 1; }
int main() { return f() - 2; }
