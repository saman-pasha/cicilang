constexpr int f(int a) { return a; } int main() { char c{f(3)}; struct P { char a; } p = { f(4) }; return c - 3 + p.a - 4; }
