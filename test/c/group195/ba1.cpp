extern "C" int printf(const char *, ...);
int o = 1;
int main() { decltype((::o)) d = ::o; d++; printf("%d\n", o); }
