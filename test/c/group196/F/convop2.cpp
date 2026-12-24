extern "C" int printf(const char *, ...);
struct X { int v; operator int() const { return v; } }; int main() { X x{6}; int arr[8] = {0, 1, 2, 3, 4, 5, 6, 7}; int *p = arr; printf("%d %d %d\n", arr[x], p[x], *(p + x)); return 0; }
