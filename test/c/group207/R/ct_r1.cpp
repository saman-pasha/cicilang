#include <cstdio>
#include <coroutine>
namespace n1 {
struct T { struct promise_type { T get_return_object() { return {}; } std::suspend_never initial_suspend() { return {}; } std::suspend_never final_suspend() noexcept { return {}; } void unhandled_exception() { } void return_void() { } }; };
struct A { int id; ~A() { printf("~A%d ", id); } bool await_ready() { return true; } void await_suspend(std::coroutine_handle<>) { } int await_resume() { return id; } };
T f() { printf("[%d] ", co_await A{1}); int n = co_await A{2} + co_await A{3}; printf("n%d ", n); co_await A{4}; printf(". "); if (co_await A{5}) printf("if "); for (int i = co_await A{6}; i < 7; i++) printf("i "); A a{7}; printf("%d ", co_await a); const int &r = co_await A{8}; printf("%d ", r); co_return; }
int go() { f(); printf("\n"); return 0; }
}
namespace n2 {
struct Acc { struct promise_type { int tot = 0; Acc get_return_object() { printf("%d\n", tot); return {}; } std::suspend_never initial_suspend() { return {}; } std::suspend_never final_suspend() noexcept { return {}; } void return_void() { } void unhandled_exception() { } }; };
Acc f(int n) { co_return; } Acc g() { co_return; } Acc h(int a, int b) { co_return; } Acc k(const char *p) { co_return; }
struct B2 { struct promise_type { int a = 1, b = 2; B2 get_return_object() { printf("%d %d\n", a, b); return {}; } std::suspend_never initial_suspend() { return {}; } std::suspend_never final_suspend() noexcept { return {}; } void return_void() { } void unhandled_exception() { } }; };
B2 m(int n) { co_return; } B2 q(int n, long o) { co_return; } B2 s(int x, int y, int z) { co_return; }
int go() { f(4); g(); h(5, 6); k("x"); m(7); q(8, 9); s(1, 2, 3); return 0; }
}
namespace n3 {
struct T { struct promise_type { T get_return_object() { return { std::coroutine_handle<promise_type>::from_promise(*this) }; } std::suspend_never initial_suspend() { return {}; } std::suspend_always final_suspend() noexcept { return {}; } void unhandled_exception() { } void return_void() { } }; std::coroutine_handle<promise_type> h; };
struct A { int id; ~A() { printf("~A%d ", id); } bool await_ready() { return false; } void await_suspend(std::coroutine_handle<>) { printf("s%d ", id); } int await_resume() { return id; } };
A mk(int n) { return A{ n }; }
T f() { A l{9}; printf("[%d] ", co_await A{1}); printf("[%d] ", co_await mk(2) + co_await mk(3)); co_await mk(4); }
int go() { for (int k = 0; k < 6; k++) { T t = f(); for (int i = 0; i < k; i++) if (!t.h.done()) t.h.resume(); printf("| "); t.h.destroy(); printf("\n"); } return 0; }
}
namespace n4 {
struct T { struct promise_type { T get_return_object() { return {}; } std::suspend_never initial_suspend() { return {}; } std::suspend_never final_suspend() noexcept { return {}; } void unhandled_exception() { printf("x "); } void return_void() { } }; };
struct A { int id; ~A() { printf("~A%d ", id); } bool await_ready() { return true; } void await_suspend(std::coroutine_handle<>) { } int await_resume() { if (id == 2) throw 1; return id; } };
struct W { int n; ~W() { printf("~W%d ", n); } A operator co_await() { return A{ n + 10 }; } };
T f() { int n = co_await A{1} + co_await A{2} + co_await A{3}; printf("%d ", n); }
T g() { printf("%d ", co_await W{5}); try { co_await A{2}; } catch (int e) { printf("c%d ", e); } }
int go() { f(); printf("\n"); g(); printf("\n"); return 0; }
}
namespace n5 {
struct T { struct promise_type { T get_return_object(){ return {}; } std::suspend_never initial_suspend(){ return {}; } std::suspend_never final_suspend() noexcept { return {}; } void unhandled_exception(){} void return_void(){} }; };
int go(){ struct M { int v; T operator()() const { printf("%d ", v); co_return; } T f(int a) { v += a; printf("%d ", v); co_return; } static T g(int b) { printf("g%d ", b); co_return; } }; M{4}(); M m{ 5 }; m.f(2); m(); M::g(9); return 0; }
}
int main() {
  printf(" = %d\n", n1::go());
  printf(" = %d\n", n2::go());
  printf(" = %d\n", n3::go());
  printf(" = %d\n", n4::go());
  printf(" = %d\n", n5::go());
}
