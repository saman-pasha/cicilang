struct R { int &r; };
struct S { int m(R x) { return x.r; } };
int main() { S s; return s.m({}); }
