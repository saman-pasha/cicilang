namespace d { int f(int); } namespace c { int g(const char *); }
int main() { return c::f(1); }
