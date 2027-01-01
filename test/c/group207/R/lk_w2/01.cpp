namespace d { int f(int); } namespace c { void f(const char *, int); }
int main() { return f(1); }
