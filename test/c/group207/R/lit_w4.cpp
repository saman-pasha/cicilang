int operator"" q(long double);
int operator"" _r(long double);
int operator""s(const char *, unsigned long);
int operator ""_t(char);
int operator"abc"_u(char);
int operator u8""_u(char);
int operator"" _A(long double);
int operator"" __b(long double);
int operator"" a_b(long double);
int operator"" _a__b(long double);
int operator""__c(char);
int operator"" i(long double);
int operator"" sv(const char *, unsigned long);
int operator"" y(unsigned long long);
namespace n { int operator"" h(unsigned long long); }
struct S { friend int operator"" ms(unsigned long long); };
template <char... C> int operator""_b();
template <class T, T... C> int operator""_d();
template <class T> int operator""_a();
template <int... C> int operator""_e();
template <char C> int operator""_f();
template <class T, class U> int operator""_h();
struct A { int k; constexpr A(int k) : k(k) { } }; template <A a> int operator""_i();
template <auto a> int operator""_j();
template <class... T> int operator""_k();
template <char... C> int operator""_l(int);
int f() { return operator""_t('a') + 'b'_t; }
