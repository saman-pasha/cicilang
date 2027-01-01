struct A { virtual void f() = 0; };
struct B : A { };
A *mk();
int main() { B b; return 0; }
