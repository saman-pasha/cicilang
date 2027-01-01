enum E2 { A2 };
struct S { int v; int add(E2 k) { return v; } };
int main() { S s{1}; return s.add(nullptr); }
