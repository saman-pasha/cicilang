extern "C" int printf(const char *, ...);
extern const int k; constexpr int ck = 3; inline constexpr int ik = 3; const int k = 3; static const int s = 3; namespace n { const int z = 3; extern const int y = 3; } struct Q { static const int m; static constexpr int c = 3; }; const int Q::m = 3;
template <const int &R> int &cnt() { static int n; return n; }
template <const int &R> struct W { static int n; int g() const { return R; } template <const int &U> int h() { return &U == &R; } }; template <const int &R> int W<R>::n = R;
template <class T, const T &R> const T *ad() { return &R; } template <const int &R> int via() { return cnt<R>() + W<R>().g(); } template <const int &R> constexpr int val = R + 1;
int main() { cnt<k>() = 1; cnt<ck>() = 2; cnt<ik>() = 3; cnt<s>() = 4; cnt<n::z>() = 5; cnt<n::y>() = 6; cnt<Q::m>() = 7; cnt<Q::c>() = 8; printf("%d %d %d %d %d %d %d %d\n", cnt<k>(), cnt<ck>(), cnt<ik>(), cnt<s>(), cnt<n::z>(), cnt<n::y>(), cnt<Q::m>(), cnt<Q::c>());
 W<k>::n = 9; printf("%d %d %d %d\n", W<s>::n, W<k>::n, W<k>().g(), W<n::z>().h<n::z>() + 2 * W<k>().h<s>()); printf("%d %d %d\n", ad<int, k>() == &k, ad<int, n::z>() == &n::z, ad<int, Q::m>() == &Q::m); printf("%d %d %d\n", via<k>(), via<s>(), val<k>); W<k> a; W<s> b; a.g(); b.g(); return 0; }
