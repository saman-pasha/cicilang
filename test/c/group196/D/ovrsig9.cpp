struct A { virtual int c(int) const = 0; virtual int d(int) = 0; virtual int e(int &) = 0; virtual int g() = 0; virtual ~A() {} };
struct C : A { int c(int) { return 2; } int d(long) { return 3; } int e(const int &) { return 4; } int g() { return 5; } };
struct D : C { int c(int) const { return 2; } int d(int) { return 3; } int e(int &) { return 4; } };
int f(A &); int g() { D d; return f(d); }
int main() { C c; return 0; }
