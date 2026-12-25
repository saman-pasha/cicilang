template <typename T> concept Small = sizeof(T) <= 4;
template <typename T> concept Adds = requires(T a, T b) {
  a + b;
  { a.size() } noexcept -> Small;
};
struct S { double size(); };
struct R { double size() noexcept; };
R operator+(R, R);
struct N { int n; };
static_assert(sizeof(int) == 4 && Small<double>);
static_assert((Adds<S>));
static_assert(Adds<R>, "adds");
static_assert(!Small<int>);
static_assert(Small<int> == false);
static_assert(requires(S s) { s.foo(); });
static_assert(requires { requires Small<double>; }, "x");
static_assert(Small<double> || Adds<int>);
static_assert(sizeof(int) == 3 && Small<double>);
int main() { return 0; }
