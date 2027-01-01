
struct S { int v; int add(const int & k) { return v; } };
int main() { S s{1}; return s.add(nullptr); }
