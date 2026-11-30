struct A { int m = 4; };
struct S : A { int f() { return m(1); } };
int main() { S s; return s.f(); }
