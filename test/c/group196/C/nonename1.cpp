// names that a compiler might keep for itself: a template named none was a syntax error (1.6.214)
extern "C" int printf(const char *, ...);
template <class T> bool none() { return sizeof(T) == 4; }
template <class... B> constexpr int unknown() { return (sizeof(B) + ... + 0); }
struct H { template <class T> T none(T t) const { return t; } template <class T> static int unknown() { return sizeof(T); } };
namespace anon { template <class T> struct none { T t; T get() const { return t; } }; template <class T> none<T> mk(T t) { return none<T>{t}; } }
enum class kind { none, unknown, yes, no };
template <int none> int nt() { return none; }
int main() {
  H h; anon::none<int> n{3};
  printf("%d %d %d %d %d\n", none<int>(), none<char>(), unknown<int, char>(), h.none<int>(4), H::unknown<char>());
  printf("%d %d %d %d\n", n.get(), anon::mk(5).get(), (int) kind::no, nt<6>());
}
