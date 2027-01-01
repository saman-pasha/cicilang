int main() { auto f = [] { return later(); }; return f() - 1; }
int later() { return 1; }
