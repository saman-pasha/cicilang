int g(int *p) { auto l = []() { return (int *)nullptr; }; return (int)(long)(p + l()); }
int main() { return 0; }
