// an item of an anonymous struct's braces for a member whose class is no aggregate and has no constructor (1.6.196)
class Pv { int a; public: int g() { return a; } };
struct X { int k; struct { int b; Pv p; }; int d; };
X x = { 1, { 2, { 3 } }, 4 };
int f() { X y = { 1, { 2, { 3 } }, 4 }; return y.k; }
int g() { X y = { 1, { 2 }, 4 }; return y.d; }
int main() { return 0; }
