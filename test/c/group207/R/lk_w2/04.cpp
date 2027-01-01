namespace d { int f(int); namespace e { int f(long); } } namespace c { int g(const char *); }
int main() { return c::f(1); }
