// refused: a volatile object's call of a member that has two overloads, neither volatile -- no candidate (1.6.152)
struct A { int f() { return 1; } int f() const { return 2; } };
int main() { volatile A a; return a.f(); }
