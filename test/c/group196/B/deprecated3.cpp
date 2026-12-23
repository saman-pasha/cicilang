// an attribute of the first declaration alone, a conversion function's (1.6.196)
[[deprecated("why")]] int f(int);
int f(int x) { return x; }
[[nodiscard]] int g(int);
int g(int x) { return x; }
struct S { [[deprecated]] int m(); [[nodiscard]] int n(); [[deprecated]] operator bool() const { return true; } };
int S::m() { return 1; }
int S::n() { return 1; }
int main() { S s; g(1); s.n(); if (s) return 2; return f(1) + s.m(); }
