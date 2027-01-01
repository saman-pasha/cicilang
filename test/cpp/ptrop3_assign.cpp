int main() { int a = 0; int *p = &a; long *q = nullptr; long *r; return (int)(p - (r = q)); }
