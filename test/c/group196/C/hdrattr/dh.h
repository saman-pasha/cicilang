#pragma once
struct K { [[deprecated("kf")]] int f(); [[deprecated]] int m; int g() { return f() + 1; } };
[[deprecated("hf")]] int hf(int);
extern "C" int hc(int) __attribute__((deprecated("hc")));
[[nodiscard]] int nd();
struct [[nodiscard]] ND { int a; }; ND mknd();
struct [[deprecated]] HT { int a; };
inline int useit() { return hf(3); }
int strl(const char *) __attribute__((nonnull));
