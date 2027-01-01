struct S { int a, b; int f(int x) { return x; } }; S gs; const int ci = 3; int g1; constexpr int S::*mp = &S::b; constexpr int (S::*mf)(int) = &S::f; constexpr const int &cr = ci; constexpr int &gr = g1; static_assert(cr == 3); static_assert(&gr == &g1); static_assert(mp == &S::b);
int main() { gs.*mp = 4; (gs.*mf)(2); mp = &S::a; cr = 5; mf = nullptr;
 constexpr static S ls{1, 2}; constexpr const S &lr = ls; static_assert(lr.b == 2); lr.a = 3; return 0; }
template <class T> struct V { static constexpr T &r = g1; }; int k() { V<int>::r = 3; V<const int>::r = 4; return 0; }
