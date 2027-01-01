extern "C" int printf(const char *, ...);
extern "C" int abs(int);
double abs(double x) { return x < 0 ? -x : x; }
extern "C" int twice(int x) { return x * 2; }
double twice(double x) { return x * 3; }
double twice_by_symbol(double) asm("_Z5twiced"); int twice_c(int) asm("twice");
int main() { printf("%g %d %d %g %g %d\n", ::abs(-2.5), abs(-3), twice(2), twice(2.5), twice_by_symbol(3), twice_c(3)); }
