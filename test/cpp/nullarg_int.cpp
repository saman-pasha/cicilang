struct S { int v; int add(int k) { return v + k; } };
int main() { S s{1}; return s.add(nullptr); }
