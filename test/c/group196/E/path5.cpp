// an inline namespace's
extern "C" int printf(const char *, ...);
inline namespace w_ { int o = 1; } int main() { decltype((::o)) d = ::o; d++; printf("%d\n", o); }
