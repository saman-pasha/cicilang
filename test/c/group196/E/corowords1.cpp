#include <coroutine>
struct Task { struct promise_type { }; };
Task a() { co_return; co_return; }
Task b() { co_return; co_return 1; }
Task c(int k) {
  if (k)
    co_return 5;
  co_return;
}
struct T3 { struct promise_type { T3 get_return_object(); std::suspend_never initial_suspend(); std::suspend_never final_suspend() noexcept; void unhandled_exception(); }; };
T3 d(int k) {
  if (k) co_return 5;
  co_return;
}
struct T4 { struct promise_type { std::suspend_never initial_suspend(); std::suspend_never final_suspend() noexcept; void return_void(); }; };
T4 e() { co_return; }
struct T5 { };
T5 f() { co_return; }
int g() { co_return 1; }
int main() {
  co_return 1;
}
