#pragma clang attribute push([[gnu::abi_tag("v1")]], apply_to = any(function, record(unless(is_union))))
struct A { int f() { return 1; } };
int g() { return 1; }
#pragma clang attribute pop
#pragma clang attribute push([[clang::annotate("x")]], apply_to = function)
int h() { return 2; }
#pragma clang attribute pop
int main() { return g() + h() - 3 + A().f() - 1; }
