// an auto && object's
extern "C" int printf(const char *, ...);
auto && o = 1; int main() { decltype((::o)) d = ::o; d++; printf("%d\n", o); }
