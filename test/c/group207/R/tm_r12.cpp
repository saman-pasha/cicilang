#include <coroutine>
extern "C" int printf(const char *, ...);
struct T { int id; T(int i) : id(i) { printf("c%d ", id); } T(T &&o) : id(o.id + 10) { printf("m%d ", id); } T(const T &o) : id(o.id + 100) { printf("k%d ", id); } ~T() { printf("d%d ", id); } };
struct Task { struct promise_type { int v = 0; Task get_return_object() { return Task{std::coroutine_handle<promise_type>::from_promise(*this)}; } std::suspend_always initial_suspend() { return {}; } std::suspend_always final_suspend() noexcept { return {}; } void return_void() { } void unhandled_exception() { } std::suspend_always yield_value(int k) { v = k; return {}; } }; std::coroutine_handle<promise_type> h; };
Task f(T a, int b, const T &c) { co_yield a.id + b; co_yield c.id; }
int main() { T r(5); { Task t = f(T(1), 2, r); printf("| "); t.h.resume(); printf("%d ", t.h.promise().v); t.h.resume(); printf("%d ", t.h.promise().v); t.h.resume(); t.h.destroy(); } printf("| "); { Task t = f(r, 2, r); t.h.resume(); printf("%d ", t.h.promise().v); t.h.destroy(); } printf("\n"); }
