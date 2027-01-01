struct Root { int k; Root(int x) : k(x) {} int operator()(int a) const { return a + k; } int operator()(int a, int b) const { return a + b + k; } }; template <class B> struct Loud : B { using B::B; using B::operator(); void operator()(const char *) const {} };
int main() { Loud<Root> l(4); l("x"); return l(1) + l(1, 2) - 12; }
