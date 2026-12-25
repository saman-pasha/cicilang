struct A { virtual int d(int) = 0; virtual int e(int &) = 0; virtual ~A() {} };
struct C : A { int q() { return 3; } };
struct D : A { int d(int) { return 3; } };
int main() { C c; D d; A *p = new C; return 0; }
