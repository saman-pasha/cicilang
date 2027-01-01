extern "C" int printf(const char *, ...);
int o = 1; int &gr = o;
int main() { decltype(::gr) b = ::o; b = 9; printf("%d\n", o); }
