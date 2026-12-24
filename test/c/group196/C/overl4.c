int printf(const char *, ...);
#define O __attribute__((overloadable))
O int el(int a) { return 1; } O int el(int a, ...) { return 2; }
O int em(long a) { return 1; } O int em(long a, ...) { return 2; }
int main(void) { printf("%d %d\n", el(1), em(2L)); return 0; }
