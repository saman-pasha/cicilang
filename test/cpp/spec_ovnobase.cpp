struct B { virtual void g() {} };
struct D : B { void f() override {} };
int main() { return 0; }
