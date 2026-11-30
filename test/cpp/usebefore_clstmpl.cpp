struct S { template <class T> T ident(T t) { return t; } int f() { int k = 1; return ident(later(k)); } };
int later(int x) { return x; }
int main() { S s; return s.f() - 1; }
