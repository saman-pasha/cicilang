long *mk() { return nullptr; }
int main() { int a = 0; int *p = &a; auto q = mk(); return (int)(p - q); }
