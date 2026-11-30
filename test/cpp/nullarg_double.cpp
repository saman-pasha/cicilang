
struct S { int v; int add(double k) { return v; } };
int main() { S s{1}; return s.add(nullptr); }
