int g() { return 1; }
int main() { int *p = &g(); return *p; }
