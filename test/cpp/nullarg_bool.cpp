
struct S { int v; int add(bool k) { return v; } };
int main() { S s{1}; return s.add(nullptr); }
