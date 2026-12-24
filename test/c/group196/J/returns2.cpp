// the returns that their functions' results take
#include <string>
#include <coroutine>
struct Q { int v; void set(int x) { return void(v = x); } void ff() { return set(1); } int g() const { if (v) return v; throw 1; } auto h() { return; } operator int() { return v; } Q &operator+=(int k) { v += k; return *this; } void lam() { auto l = [this] { return v; }; auto m = [] {}; l(); return m(); } ~Q() { return; } Q() : v(0) { if (v) return; } };
template<class T> struct M { T t; T get() { return t; } void put(T x) { t = x; return; } auto f() { return t; } void each() { return void(); } template<class U> U as() { return U(t); } decltype(auto) r() { return (t); } };
template<class T> void app(T f) { return f(); }
template<class R> R def() { return R(); }
struct task { struct promise_type { task get_return_object() { return {}; } std::suspend_never initial_suspend() { return {}; } std::suspend_never final_suspend() noexcept { return {}; } void return_void() {} void unhandled_exception() {} }; };
task co() { co_return; }
int main() { Q q; q.set(2); q.ff(); q += 3; q.h(); q.lam(); M<int> m{4}; m.put(5); m.each(); app([] {}); def<void>(); M<std::string> s{"a"}; co(); return q.g() + m.get() + m.f() + m.as<long>() + m.r() + (int)s.get().size() + def<int>() == 4 + 20 + 1 ? 0 : 1; }
