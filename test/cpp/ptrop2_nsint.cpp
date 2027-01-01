namespace n { int k = 2; }
int g(int *p) { return p == n::k; }
int main() { return 0; }
