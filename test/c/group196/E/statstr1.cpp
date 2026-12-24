extern "C" int printf(const char *, ...);
struct D { static constexpr char tag[] = "abc"; static constexpr int n = sizeof(tag); static constexpr char four[4] = "abc"; static constexpr char two[][3] = {"a", "bc"}; static constexpr char eight[8] = "abc"; static constexpr const char *names[] = {"x", "yy"}; int f() { return tag[1]; } };
struct E { static inline char tag[] = "abc"; static inline const wchar_t w[] = L"xy"; enum { len = sizeof(tag) - 1 }; };
template <class T> struct F { static constexpr char tag[] = "abc"; T t; static constexpr int n = sizeof(tag) + sizeof(t); };
int main() { D d; E::tag[0] = 'z'; printf("%s %d %s %s %s %s %d\n", D::tag, D::n, D::four, D::two[1], D::eight, D::names[1], d.f()); printf("%s %d %d %s %d\n", E::tag, (int) sizeof(E::w), E::len, F<int>::tag, F<short>::n); }
