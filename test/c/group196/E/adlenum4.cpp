namespace n { struct S {}; enum class e { a }; int f(S) { return 1; } int g(e) { return 1; } int h(e, int) { return 3; } }
int f(n::S) { return 2; }
int main() { n::S s; return f(s); }
