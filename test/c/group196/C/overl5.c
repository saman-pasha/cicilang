int printf(const char *, ...);
#define O __attribute__((overloadable))
O int en(int a, int b) { return 1; } O int en(int a, ...) { return 2; }
O int eo(int a, double b) { return 1; } O int eo(int a, ...) { return 2; }
int main(void) { printf("%d %d %d\n", en(1, 2), eo(1, 2), en(1, 2, 3)); return 0; }
