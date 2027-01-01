// 1.6.214: ... of a template's instances, by deduction
using size_t = decltype(sizeof 0); template <size_t I, class T> struct Leaf { T v; }; struct Im : Leaf<0, int>, Leaf<1, char> { constexpr Im(int a, char b) : Leaf<0, int>{a}, Leaf<1, char>{b} {} };
template <size_t I, class T> constexpr const T &at(const Leaf<I, T> &l) { return l.v; } constexpr Im k(3, 'c'); static_assert(at<1>(k) == 'c');
constexpr char g(const Leaf<1, char> &l) { return l.v; } static_assert(g(k) == 'c'); constexpr const Leaf<1, char> &r = k; static_assert(r.v == 'c'); static_assert(static_cast<const Leaf<1, char> &>(k).v == 'c');
int main() {}
