extern "C" int printf(const char *, ...);
template <class G> struct Gen { G g; }; template <class G> Gen(G) -> Gen<G>;
constexpr auto twice = [](auto f) { return [f](auto g) { return Gen{[f, g]() mutable -> decltype(g.g()) { return f(g.g()) * 2; }}; }; };
int main() { auto t = twice([](int x) { return x + 1; }); printf("%d\n", t(Gen{[] { return 5; }}).g()); }
