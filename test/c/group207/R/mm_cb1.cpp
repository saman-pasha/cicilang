template <class G> struct Gen { G g; template <class F> int each(F f) { return f(g()); } };
template <class G> Gen(G) -> Gen<G>;
constexpr auto iota = [](int a) { return Gen{[a]() mutable -> int { return a++; }}; };
constexpr auto map = [](auto fn) { return [fn](auto g) { return Gen{[g, fn]() mutable -> int { return fn(g.g()); }}; }; };
int main() { return map([](int v) { return v * v; })(iota(3)).each([](int x) { return x; }); }
