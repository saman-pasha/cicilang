// AN ATTRIBUTE THAT CLANG DOES NOT KNOW, IN C++, for the driver gate (1.6.167; ../c/syslib/include/lk_attrs.h): the places
// that C++ adds -- a member, a class's key, an enumeration, a namespace, a statement, a lambda, a template --, C++17's
// `using' prefix, the names that C++ alone has, and a macro's. Each line's words are clang++'s
#include <lk_attrs.h>
#define CLD [[gnu::cld]]
struct S { [[nodiscrd]] int m() const; int g [[gnu::unsed]]; };
[[using gnu: noinline, cld]] void f1();
[[using gnuu: noinline]] void f2();
class [[gnu::pcked]] C {};
enum class [[deprected]] E { A [[maybe_unusd]] };
namespace [[gnu::visiblity("default")]] N {}
void f3() { [[liekly]]; [[lkely]] if (true) {} int a [[gnu::unsed]] = 0; (void)a; }
template <class T> [[noretrun]] void f4(T);
__attribute__((unsed)) int v5;
[[gnu::unused, gnu::hott, clang::optnon]] void f6();
[[carries_dependncy]] void f7();
[[no_unique_adress]] int v8;
[[maybe_unused]] int v9;
[[nodiscard, gnu::cold, clang::optnone]] int f10();
CLD void f11();
LK_BR void f12();
LK_WRAP(noretrun) void f13();
[[gsl::suppress("x")]] int v14;
[[gsl::supress("x")]] int v15;
#ifdef NOPE
[[gnu::unsed]] int v16;
#endif
int main() { return v5 + v8; }
