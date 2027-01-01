// the program's function beside a template of std of its name, which nothing brings (1.6.214)
#include <tuple>
int apply(int (*f)(int), int k) { return f(k); }
int get(int k) { return k; } int swap(int a, long b) { return a; }
int main() { return apply([](int k) { return k; }, 4) - 4 + get(0) + swap(0, 1); }
