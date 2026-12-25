extern "C" int printf(const char *, ...);
struct Base { enum { K = 1 }; typedef int T; int d = 5; };
struct Mid : virtual Base { };
struct Oth : virtual Base { enum { K = 2 }; typedef long long T; };
struct Bot : Mid, Oth { int k() const { return K; } T t() const { return 7; } };
int main() {
  Bot b;
  printf("%d %d %d %d\n", int(Bot::K), b.k(), int(sizeof(Bot::T)), int(sizeof b.t()));
  extern int more(); return more();
}
struct Lg { static const int lim = 3; static constexpr char tag = 'a'; struct In { int v = 1; }; enum class E : char { P }; };
struct L1 : virtual Lg {}; struct L2 : virtual Lg { static const int lim = 30; static constexpr char tag = 'b'; struct In { int v = 10, w = 11; }; enum class E : short { P, Q }; };
struct L3 : L1, L2 { int g() const { int a[lim]; return int(sizeof a) + In().w + int(sizeof(E)); } };
template <int N> struct Nn { static const int v = N; };
int more() { L3 x; printf("%d %d %c %d %d %d\n", x.g(), L3::lim, L3::tag, L3::In().v, Nn<L3::lim>::v, int(L3::E::Q)); return x.lim; }
