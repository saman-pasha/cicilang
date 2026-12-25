#include <coroutine>
struct Task { struct promise_type { }; };
Task count() { co_return; }
struct T2 { struct promise_type { T2 get_return_object(); std::suspend_never initial_suspend(); }; };
T2 c2() { co_return; }
struct T3 { struct promise_type { T3 get_return_object(); std::suspend_never initial_suspend(); std::suspend_never final_suspend() noexcept; void unhandled_exception(); }; };
T3 c3() { co_return 1; }
T3 c4() { co_yield 1; }
T3 c5() { co_await 1; }
int main() { co_return 1; }
