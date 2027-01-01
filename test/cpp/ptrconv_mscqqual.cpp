struct O { static int g(int *p) { return *p; } };
int main() { const int c = 1; return O::g(&c) - 1; }
