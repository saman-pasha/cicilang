struct O { static int g(int *p) { return *p; } static int g(char *p) { return *p; } static int h() { long l = 2; return g(&l); } };
int main() { return O::h(); }
