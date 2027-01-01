namespace d { int f(int); namespace e { int f(long); } }
int main() { return f(1); }
