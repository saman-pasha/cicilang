#include <coroutine>
extern "C" int printf(const char *, ...);
struct T1 { struct promise_type { T1 get_return_object() { return {}; } std::suspend_never initial_suspend() { return {}; } std::suspend_never final_suspend() noexcept { return {}; } void unhandled_exception() {} void return_void() {} }; }; T1 f1() { co_await std::suspend_never(); return {}; } int go1() { f1(); }
struct T2 { struct promise_type { T2 get_return_object() { return {}; } std::suspend_never initial_suspend() { return {}; } std::suspend_never final_suspend() { return {}; } void unhandled_exception() {} void return_void() {} }; }; T2 f2() { co_return; } int go2() { f2(); }
struct T3 { struct promise_type { T3 get_return_object() { return {}; } std::suspend_never initial_suspend() { return {}; } std::suspend_never final_suspend() noexcept { return {}; } void unhandled_exception() {} void return_void() {} void return_value(int) {} }; }; T3 f3() { co_return; } int go3() { f3(); }
struct T4 { struct promise_type { T4 get_return_object(){ return {}; } std::suspend_never initial_suspend(){ return {}; } std::suspend_never final_suspend(){ return {}; } void unhandled_exception(){} void return_void(){} }; };
T4 f4(){ co_return; } int go4(){ f4(); }
struct T5 { struct promise_type { T5 get_return_object(){ return {}; } std::suspend_never initial_suspend(){ return {}; } std::suspend_never final_suspend() noexcept { return {}; } void unhandled_exception(){} void return_void(){} }; };
T5 f5(){ return T5{}; co_return; } int go5(){ f5(); }
struct T6 { struct promise_type { T6 get_return_object(){ return {}; } std::suspend_never initial_suspend(){ return {}; } std::suspend_never final_suspend() noexcept { return {}; } void unhandled_exception(){} void return_void(){} }; };
T6 f6(){ try { throw 1; } catch(...) { co_await std::suspend_never{}; } } int go6(){ f6(); }
struct T7 { struct promise_type { T7 get_return_object(){ return {}; } std::suspend_never initial_suspend(){ return {}; } std::suspend_never final_suspend() noexcept { return {}; } void unhandled_exception(){} void return_void(){} }; };
T7 f7(){ int y7=sizeof(co_await std::suspend_never{}, 1); co_return; } int go7(){ f7(); }
struct T8 { struct promise_type { T8 get_return_object(){ return {}; } std::suspend_never initial_suspend(){ return {}; } std::suspend_never final_suspend() noexcept { return {}; } void unhandled_exception(){} void return_void(){} }; };
T8 f8(int n8, ...){ co_return; } int go8(){ f8(1); }
struct T9 { struct promise_type { T9 get_return_object(){ return {}; } std::suspend_never initial_suspend(){ return {}; } std::suspend_never final_suspend() noexcept { return {}; } void unhandled_exception(){} void return_void(){} }; };
constexpr T9 f9(){ co_return; } int go9(){ f9(); }
struct T10 { struct promise_type { T10 get_return_object(){ return {}; } std::suspend_never initial_suspend(){ return {}; } std::suspend_never final_suspend() noexcept { return {}; } void unhandled_exception(){} void return_void(){} void return_value(int){} }; };
T10 f10(){ co_return; } int go10(){ f10(); }
struct T11 { struct promise_type { T11 get_return_object(){ return {}; } std::suspend_never initial_suspend(){ return {}; } std::suspend_never final_suspend() noexcept { return {}; } void unhandled_exception(){} void return_void(){} }; };
struct A11 { bool await_ready(){ return true; } int await_suspend(std::coroutine_handle<>){ return 1; } int await_resume(){ return 1; } };
T11 f11(){ co_await A11{}; } int go11(){ f11(); }
int main() { return 0; }
