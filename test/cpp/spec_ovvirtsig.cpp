struct B { virtual void f(int) {} };
struct D : B { virtual void f() override {} };
int main() { return 0; }
