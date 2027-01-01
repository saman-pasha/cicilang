struct S { int v; int get() { return v; } };
void f(const S &r) { r.get(); }
int main() { S s{}; f(s); return 0; }
