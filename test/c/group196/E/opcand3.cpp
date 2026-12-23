extern "C" int printf(const char *, ...);
struct B { int v; }; struct C { int v; int operator+(int k) const { return v + k; } }; struct K { K(B) {} }; struct E { int v; int operator+(K) const { return 9; } };
int l(E e, B b) { return e + b; }
int j(C c, B b) { return c + b; }
int k(C c, B *b) { return c + b; }
int m(C c) { return c + "a"; }
int main() { }
struct R { int v; int operator-(const int &k) const { return v - k; } }; int nr(R s) { return s - nullptr; }
