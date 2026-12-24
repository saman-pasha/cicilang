template <class T> struct V { T a; void push(T); }; struct B { int z; };
struct A : public B { public: V<int> v; int k @; };
template <class T> int f(T t) { V<T> w; return w.a @ + 1; }
namespace n { struct Q { int a; }; }
int g(int x) { n::Q q; q.a = 1; return q.a @ ; }
int h(int x) { V<int> v; v.push(3) @; return 0; }
int i(int x) { auto l = [&](int y) { return y @; }; return l(x); }
int j(int x) { auto l = [=](int y) -> int { if (y > 1) y++ @; return y; }; return l(x); }
class C : B { int m; protected: int q[3] @; };
[[nodiscard]] int k(int x) { [[maybe_unused]] int u = 3 @; return u; }
extern "C" int m(int x) { return x @; }
template <class T> struct W : V<T> { void g() { this->a = T() @; } };
enum class E { a, b }; int o(E e) { return e == E::a @; }
int p(int x) { V<int> v @; return 0; }
int main() { return 0; }
