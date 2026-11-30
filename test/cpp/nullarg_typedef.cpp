typedef int I;
struct S { int v; int sub(I k) { return v; } };
int main() { S s{1}; return s.sub(nullptr); }
