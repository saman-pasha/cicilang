extern "C" int printf(const char *, ...);
enum class F { a = 3 }; F operator,(F f, int k) { printf("F%d ", k); return f; } F operator+(F f, int k) { printf("P%d ", k); return f; }
int main() { F g = F::a; F f = F::a + 9; f = (g, 9); f = (F::a, 9); }
