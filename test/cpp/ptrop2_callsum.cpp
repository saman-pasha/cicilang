int *f();
int g(int *p) { return (int)(long)(p + f()); }
int main() { return 0; }
