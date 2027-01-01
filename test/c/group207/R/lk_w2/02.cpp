namespace d { int f(int); } namespace c { int f(const char *); }
int main() { return f(1); }
