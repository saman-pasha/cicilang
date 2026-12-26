#include <coroutine>
#include <cstdio>
#include <utility>
template <class T> struct Gen { struct promise_type { T v; Gen get_return_object() { return Gen{std::coroutine_handle<promise_type>::from_promise(*this)}; } std::suspend_always initial_suspend() noexcept { return {}; } std::suspend_always final_suspend() noexcept { return {}; } std::suspend_always yield_value(T x) { v = x; return {}; } void return_void() {} void unhandled_exception() {} };
  std::coroutine_handle<promise_type> h; explicit Gen(std::coroutine_handle<promise_type> h) : h(h) {} Gen(Gen &&o) noexcept : h(std::exchange(o.h, nullptr)) {} ~Gen() { if (h) h.destroy(); }
  bool next() { h.resume(); return !h.done(); } };
Gen<int> iota(int a, int b) { for (; a < b; ++a) co_yield a; }
int main() { auto g = iota(3, 6); int s = 0; while (g.next()) s = s * 10 + g.h.promise().v; printf("%d\n", s); }
