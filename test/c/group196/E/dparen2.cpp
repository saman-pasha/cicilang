// the reduction
extern "C" int printf(const char *, ...);
int o = 1;
decltype(auto) gd = (o);
int main() { decltype(auto) d = (o); d++; gd++; printf("%d\n", o); int k = 4; decltype(auto) e = (k); e = 9; decltype(auto) c = k; c = 1; printf("%d\n", k); }
