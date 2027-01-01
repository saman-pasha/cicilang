const char *s = __func__;
struct S { const char *a = __func__; int n = sizeof __func__; S(const char *q = __func__) : b(__func__) {} const char *b; static constexpr const char *c = __func__; int k[sizeof __func__]; };
int f(const char *p = __PRETTY_FUNCTION__);
namespace n { auto l = [] { return __func__; }; const char *z = __FUNCTION__; }
template <class T> struct U { const char *m = __func__; };
U<int> u;
