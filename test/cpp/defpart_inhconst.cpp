struct A { A(int) {} };
struct B : A { using A::A; const int c; };
int main() { B b(3); (void)b; return 0; }
