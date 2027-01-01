struct A { virtual void f() = 0; virtual int g() = 0; };
struct M { A a; };
int main() { return 0; }
