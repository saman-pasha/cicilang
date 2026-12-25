extern "C" int printf(const char *, ...);
constexpr int sq(int x) { return x * x; }
constexpr int fact(int n) { int r = 1; for (int i = 2; i <= n; ++i) r *= i; return r; }
namespace cfg { constexpr int width = 4; inline constexpr int table[] = {1, 1, 2, 3, 5, 8}; enum Mode { off, on = sq(3), max = on + 1 }; template <int N> constexpr int pw = 2 * pw<N - 1>; template <> constexpr int pw<0> = 1; }
struct Dims { static constexpr int w = cfg::width, h = sq(w) - 1; static const int n = w * h; static constexpr double ratio = double(w) / h; int cells[n]; enum { half = n / 2, bits = sizeof(cells) * 8 }; static constexpr int primes[] = {2, 3, 5, 7}; static constexpr const char *nm = "dims"; static constexpr char tag[] = "abc"; };
const int Dims::n;
template <class T, int N = sizeof(T)> struct Buf { static constexpr int size = N * 2; unsigned char raw[size]; static constexpr bool small = N <= 4; using type = T; static constexpr T zero{}; int count() const { return size + (small ? 1 : 0); } };
template <int... Ns> struct Sum { static constexpr int value = (Ns + ... + 0); static constexpr int cnt = sizeof...(Ns); static constexpr int arr[cnt + 1] = {Ns..., -1}; };
template <class A, class B> struct same { static constexpr bool value = false; }; template <class A> struct same<A, A> { static constexpr bool value = true; };
struct Pt { int x, y; constexpr Pt(int a, int b) : x(a), y(b) {} constexpr Pt operator+(Pt o) const { return Pt(x + o.x, y + o.y); } constexpr int dot(const Pt &o) const { return x * o.x + y * o.y; } constexpr bool operator<(const Pt &o) const { return x < o.x || (x == o.x && y < o.y); } };
constexpr Pt org{1, 2}, far = org + Pt(3, 4); static_assert(far.dot(org) == 16 && org < far);
struct Str { const char *p; int n; constexpr Str(const char *s) : p(s), n(0) { while (s[n]) ++n; } constexpr char operator[](int i) const { return p[i]; } constexpr int find(char c) const { for (int i = 0; i < n; i++) if (p[i] == c) return i; return -1; } };
constexpr Str hello("hello"); static_assert(hello.n == 5 && hello[1] == 'e' && hello.find('l') == 2 && hello.find('z') < 0);
constexpr unsigned hash(const char *s, unsigned h = 5381) { return *s ? hash(s + 1, h * 33 + (unsigned char) *s) : h; }
struct Arr { int d[5]{}; constexpr Arr() { for (int i = 0; i < 5; i++) d[i] = i * i; } constexpr int sum() const { int s = 0; for (int x : d) s += x; return s; } }; constexpr Arr arr5;
template <Pt P> int nttp() { return P.x * 100 + P.y; }
int classify(const char *s) { switch (hash(s)) { case hash("one"): return 1; case hash("two"): return 2; default: return 0; } }
int main() {
  int a[Dims::h]; int b[cfg::pw<5>]; int c[arr5.sum()]; char d[hello.n + 1];
  printf("%d %d %d %d %d\n", (int) (sizeof a / sizeof *a), (int) (sizeof b / 4), (int) (sizeof c / 4), (int) sizeof d, (int) sizeof(Dims));
  printf("%d %d %d %d %g %s %s %d\n", Dims::w, Dims::n, Dims::half, Dims::bits, Dims::ratio, Dims::nm, Dims::tag, Dims::primes[2]);
  printf("%d %d %d %d\n", cfg::on, cfg::max, cfg::table[5], cfg::pw<10>);
  Buf<double> bd; Buf<char, 3> bc; printf("%d %d %d %d %g\n", bd.count(), bc.count(), (int) sizeof bd, (int) sizeof bc, Buf<double>::zero);
  printf("%d %d %d %d\n", Sum<1, 2, 3>::value, Sum<>::cnt, Sum<4, 5>::arr[1], Sum<4, 5>::arr[2]);
  printf("%d %d\n", same<Buf<int>::type, int>::value, same<decltype(Dims::w), const int>::value);
  printf("%d %d %d\n", classify("one"), classify("two"), classify("three")); printf("%d %d\n", nttp<far>(), nttp<Pt{7, 8}>());
  constexpr int k = [] { int s = 0; for (int i = 1; i <= 4; i++) s += sq(i); return s; }(); static_assert(k == 30); constexpr auto cube = [](int x) { return x * x * x; }; static_assert(cube(3) == 27); int e[cube(2)]; printf("%d %d %d\n", k, (int) sizeof e, fact(6));
  constexpr const int *pp = &cfg::table[2]; static_assert(*pp == 2 && pp[1] == 3 && pp - cfg::table == 2); const int &rr = Dims::primes[3]; printf("%d %d\n", *pp, rr);
  enum { X = sizeof(int[Dims::w]), Y = alignof(double), Z = X | Y }; printf("%d %d %d\n", X, Y, Z);
}
