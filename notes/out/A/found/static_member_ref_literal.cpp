#include <cstdio>
struct S { static inline const char (&k)[3] = "xy"; };
struct U { static constexpr const char *const &p = "pp"; };
int main() { printf("%s %s\n", S::k, U::p); }
