struct A { int z = nosuch(1, 2); A() : z(1) {} };
struct B { int z = nosuch2; B() : z(1) {} };
int main() { return 0; }
