#pragma clang attribute push(__attribute__((section("k"), packed)), apply_to = variable(is_global))
#pragma clang attribute pop
#pragma clang attribute push(__attribute__((annotate("x"))), apply_to = function)
int f(void);
#pragma clang attribute pop
#pragma clang attribute pop
#pragma clang attribute push(__attribute__((packed)), apply_to = record)
#pragma clang attribute push(__attribute__((unsed)), apply_to = function)
#pragma clang attribute push(__attribute__((section("a"))))
#pragma clang attribute push(__attribute__((section("a"))), apply_to = foo)
#pragma clang attribute bar
#pragma clang attribute push(__attribute__((annotate("x"))), apply_only_to = variable)
#pragma clang attribute push(__attribute__((annotate("x"))), apply_to = variable(foo))
#pragma clang attribute push()
#pragma clang attribute push(__attribute__((annotate("x"))), apply_to = any(function, variable, function))
#pragma clang attribute (__attribute__((cold)), apply_to = function)
#pragma clang attribute push(__attribute__((section("a"))), apply_to = function)
int v1;
#pragma clang attribute pop
#pragma clang attribute push(__attribute__((cold, section("b"))), apply_to = function)
int f2(void);
