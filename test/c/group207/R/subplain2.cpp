struct S { int a; };
struct I { int v; operator int() const { return v; } };
int main() { S s{1}; I k{0}; return s[k]; }
