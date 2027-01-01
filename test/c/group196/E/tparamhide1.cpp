extern "C" int printf(const char *, ...);
int total = 7;
template <class T, int total = 4> struct P { T a[total]; int s() { return total; } };
int main() { P<int> p; printf("%d %d\n", p.s(), (int) sizeof(p)); }
