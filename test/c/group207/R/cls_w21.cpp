struct A { enum class E { a, b }; int f() { int x = E::a; return E::b; } };
int main() { }
