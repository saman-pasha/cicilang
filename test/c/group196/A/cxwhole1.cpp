// one value of the record itself in the braces, to the constant evaluator (1.6.218; [dcl.init.list]/3.2)
extern "C" int printf(const char *, ...);
struct Ar { int v[4]; constexpr int &operator[](int i) { return v[i]; } constexpr const int &operator[](int i) const { return v[i]; } };
template <class T, T... Vs> struct PS {
  static constexpr Ar make() { T vals[sizeof...(Vs)] = {Vs...}; Ar sums{{}}; T run = 0; for (int i = 0; i != (int)sizeof...(Vs); i++) { sums[i] = run; run += vals[i]; } return sums; }
  static constexpr int one() { T vals[sizeof...(Vs)] = {Vs...}; return vals[2]; }
  static constexpr int two() { return sizeof...(Vs); }
  static constexpr int three() { Ar sums{{}}; sums[1] = 5; return sums[1]; }
  static constexpr int four() { return make()[3]; }
  static constexpr int five() { return make().v[3]; }
  static constexpr Ar result{make()}; static constexpr Ar r2 = make();
  static constexpr T get(int i) { return result[i]; } static constexpr T get2(int i) { return r2[i]; } static constexpr T get3(int i) { return result.v[i]; }
};
struct N { static constexpr Ar make() { Ar a{{}}; a[3] = 12; return a; } };
constexpr Ar gr{N::make()}; constexpr Ar gr2 = N::make();
int main() { using P = PS<int, 3, 4, 5, 6>; constexpr int a = P::one(), b = P::two(), c = P::three(), d = P::four(), e = P::five(), f = P::get(3), g = P::get2(3), h = P::get3(3), i = P::result[3], j = P::result.v[3], k = 1, l = 1, m = gr[3], n = gr2[3]; printf("%d %d %d %d %d %d %d %d %d %d | %d %d %d %d\n", a, b, c, d, e, f, g, h, i, j, k, l, m, n); }
struct Pq { int x, y; }; constexpr Pq pa{1, 2}; constexpr Pq pb{pa}; struct H { Pq p; int z; }; constexpr H ha{pa, 3}; constexpr H hb{pa}; constexpr Pq ps[2] = {{3, 4}, {5, 6}}; constexpr Pq pc{ps[1]}; constexpr Pq pd{ha.p};
static_assert(pb.y == 2 && hb.p.y == 2 && hb.z == 0 && ha.z == 3 && pc.x == 5 && pd.y == 2);
