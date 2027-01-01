struct O { static int g(int *p) { return *p; } static int g(char *p) { return *p; } };
int main() { long l = 2; return O::g(&l); }
