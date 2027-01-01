struct S { int k; S(int a) : k(a) {} };
struct A { int x, y; };
S &r1 = {5};
int main() { return r1.k; }
