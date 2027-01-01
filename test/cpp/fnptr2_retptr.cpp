void g(double) {}
void g2(int) {}
int g3(double) { return 0; }
int g4(int, ...) { return 0; }
long *g5(int) { return 0; }
int main() { int *(*p)(int) = g5; return 0; }
