double f();
int g(int *p) { return p != f(); }
int main() { return 0; }
