struct A { virtual int c(int) const { return 1; } virtual ~A() {} };
struct A2 { virtual int d(int, char) = 0; virtual int d(long) { return 1; } };
struct B : A { int c(int) override { return 2; } };
struct B1 : A { int c(long) const override { return 2; } };
struct B2 : A2 { int d(int) override { return 2; } };
struct B3 : A, A2 { int c() override { return 2; } };
struct B4 : A { virtual int c(int) volatile override { return 2; } };
int main() { B b; return b.c(1); }
