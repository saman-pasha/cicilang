struct S { int *get(); };
int g(S s, int *p) { return (int)(long)(p + s.get()); }
int main() { return 0; }
