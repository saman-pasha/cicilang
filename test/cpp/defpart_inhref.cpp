struct A { A(int = 0) {} };
struct B : A { using A::A; int &r; };
int main() { B b; (void)b; return 0; }
