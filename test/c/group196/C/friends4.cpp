// a call of a hidden friend that no argument's class finds, with a conversion to the class and with none (1.6.196)
struct A { int k; A(int x) : k(x) {} friend int one(const A &a) { return a.k; } friend int two(int a) { return a; } };
struct B { int k; friend int one(const B &a) { return a.k; } friend int three(const B &a) { return a.k; } };
struct Z { int z; };
int g3() { return one(5); }
int g4() { return two(5); }
int g5() { return three(5) + 1; }
int g6() { Z z{1}; return three(z); }
int g7(B b, double d) { return three(b) + one(d); }
int g8() { return three({5}); }
int g9() { int two(int); return three(nullptr) + two(3); }
int main() { return 0; }
