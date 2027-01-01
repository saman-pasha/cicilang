#pragma once
__attribute__((overloadable)) static inline int hh(int a) { return a + 1; }
__attribute__((overloadable)) static inline int hh(double a) { return a + 2; }
[[clang::overloadable]] int ext(int); [[clang::overloadable]] int ext(char *);
