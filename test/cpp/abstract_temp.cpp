struct A { virtual void f() = 0; };
void g(const A &);
int main() { g(A()); return 0; }
