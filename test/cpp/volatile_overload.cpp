// two methods that differ only by volatile: overload resolution by volatile is not done yet, refused by name (1.6.149)
struct A { int v; int f() { return 1; } int f() volatile { return 2; } };
int main() { A a{0}; return a.f(); }
