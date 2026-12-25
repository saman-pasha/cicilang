#pragma clang attribute push([[gnu::abi_tag("v1")]], apply_to = any(function, record))
struct A { int f(); };
int g() { return 1; }
#pragma clang attribute pop
#pragma clang attribute push(__attribute__((__annotate__("x"))), apply_to = function)
int h() { return 2; }
#pragma clang attribute pop
int main() { return g() + h() - 3; }
