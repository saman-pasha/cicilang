struct O { int g(int *p) { return *p; } int g(char *p) { return *p; } };
int main() { O o; long l = 2; return o.g(&l); }
