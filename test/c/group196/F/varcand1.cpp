int f(int a) { return a + 1; }
int f(int a, ...) { return a + 100; }
struct S { int m(int); int m(int, ...); static int s(int); static int s(int, ...); };
int g() { return ::f(); }
int main() { S s; s.m(1); S::s(1); s.m(); S::s(); return f(1); }
