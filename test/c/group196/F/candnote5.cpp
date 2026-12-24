struct Tag { int a; }; struct S { void m(int k) { } }; void v(int n, ...);
int main() { Tag t; S s; s.m(t); return 0; }
