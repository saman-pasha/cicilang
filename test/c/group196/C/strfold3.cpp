static_assert(__builtin_strlen("ab") < 3, "");
static_assert(__builtin_strlen((const char *)"ab") < 3, "");
static_assert(__builtin_strlen((const char *)"ab") < (unsigned long)3, "");
static_assert((unsigned long)3 > 2, "");
extern "C" int printf(const char *, ...);
constexpr const char *q = "hello";
constexpr char arr[] = "abc\0def";
template <int N> struct A { enum { v = N }; };
template <class T> int tl(T t) { return __builtin_strlen(t) + A<__builtin_strlen("four")>::v; }
int main() { __builtin_strlen("a"); __builtin_strcmp("a", "b"); const char *p = "xyz"; printf("%d %d %d %d\n", (int)__builtin_strlen(p), (int)__builtin_strlen(q), (int)__builtin_strlen(arr), tl("ab")); 
  static int n[__builtin_strlen("abc")]; printf("%d\n", (int)sizeof n); }
