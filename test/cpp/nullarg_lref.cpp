
struct S { int v; int add(int & k) { return v; } };
int main() { S s{1}; return s.add(nullptr); }
