struct S { int s = 2; S() {} }; int f3(S &&) { return 1; } int f3(...) { return 3; } int f2(S &&) { return 1; } int f2(int) { return 2; }
int main() { S s; return f3(s); }
