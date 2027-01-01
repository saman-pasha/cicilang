#include <coroutine>
#include <cstdio>
#include <utility>
#include <exception>
#include <iterator>
// a generator, a lazy task and a scheduler of coroutines
template <class T> struct Gen { struct promise_type { T v; std::exception_ptr e; Gen get_return_object() { return Gen{ std::coroutine_handle<promise_type>::from_promise(*this) }; } std::suspend_always initial_suspend() noexcept { return {}; } std::suspend_always final_suspend() noexcept { return {}; } std::suspend_always yield_value(T x) { v = std::move(x); return {}; } void return_void() { } void unhandled_exception() { e = std::current_exception(); } };
  std::coroutine_handle<promise_type> h; explicit Gen(std::coroutine_handle<promise_type> h) : h(h) { } Gen(Gen &&o) noexcept : h(std::exchange(o.h, nullptr)) { } ~Gen() { if (h) h.destroy(); }
  struct It { std::coroutine_handle<promise_type> h; bool operator!=(std::default_sentinel_t) const { return !h.done(); } It &operator++() { h.resume(); if (h.done() && h.promise().e) std::rethrow_exception(h.promise().e); return *this; } const T &operator*() const { return h.promise().v; } };
  It begin() { It i{ h }; ++i; return i; } std::default_sentinel_t end() { return {}; } };
Gen<int> iota(int a, int b) { for (; a < b; ++a) co_yield a; } Gen<int> evens(Gen<int> g) { for (int x : g) if (x % 2 == 0) co_yield x; }
Gen<int> bad() { co_yield 1; throw 42; }
struct Task { struct promise_type { int r = 0; std::coroutine_handle<> back; Task get_return_object() { return { std::coroutine_handle<promise_type>::from_promise(*this) }; } std::suspend_always initial_suspend() noexcept { return {}; } auto final_suspend() noexcept { struct A { bool await_ready() noexcept { return false; } std::coroutine_handle<> await_suspend(std::coroutine_handle<promise_type> h) noexcept { auto b = h.promise().back; return b ? b : std::noop_coroutine(); } void await_resume() noexcept { } }; return A{}; } void return_value(int v) { r = v; } void unhandled_exception() { std::terminate(); } };
  std::coroutine_handle<promise_type> h; bool await_ready() const { return false; } std::coroutine_handle<> await_suspend(std::coroutine_handle<> c) { h.promise().back = c; return h; } int await_resume() { int r = h.promise().r; h.destroy(); return r; } };
Task leaf(int x) { co_return x * 2; } Task sum(int n) { int s = 0; for (int i = 1; i <= n; ++i) s += co_await leaf(i); co_return s; }
int main() { for (int x : evens(iota(1, 9))) printf("%d ", x); printf("\n"); try { for (int x : bad()) printf("%d ", x); } catch (int e) { printf("caught %d\n", e); } Task t = sum(4); t.h.resume(); printf("%d %d\n", t.h.done(), t.h.promise().r); t.h.destroy(); }
