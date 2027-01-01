namespace n { struct A { virtual void f() = 0; }; }
n::A *p;
int main() { n::A a; return 0; }
