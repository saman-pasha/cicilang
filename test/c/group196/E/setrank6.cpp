// a plain function that the call saw not, one that its condition leaves out, one with an ellipsis and one with defaults, beside a template of the name
extern "C" int printf(const char *, ...);
struct N {}; enum En { en }; struct K { K(int) {} K(const char *) {} };
template<class T> int late(T, double) { return 2; } int use(N n) { return late(n, 'c'); } int late(N, int) { return 1; }
int cond(N, int k) __attribute__((enable_if(k > 5, ""))) { return 1; } template<class T> int cond(T, double) { return 2; }
int el(N, ...) { return 1; } template<class T> int el(T, double) { return 2; } int df(N, int, int = 3) { return 1; } template<class T> int df(T, double, char = 'c') { return 2; }
int us(K, int) { return 1; } template<class T> int us(K, T) { return 2; } int nu(int *, int) { return 1; } template<class T> int nu(T *, double) { return 2; }
int bo(bool, N) { return 1; } template<class T> int bo(void *, T) { return 2; } int eu(int, N) { return 1; } template<class T> int eu(long, T) { return 2; }
int cl(N *, int) { return 1; } int cl(N, int) { return 3; } template<class T> int cl(T, double) { return 2; } int ms(int &, int) { return 1; } template<class T> int ms(T, double) { return 2; }
template<class T> struct Bx { T v; Bx(T x) : v(x) {} template<class U> Bx(const Bx<U> &b) : v((T)(b.v + 1)) {} operator int() const { return 7; } };
int fo(Bx<int>) { return 1; } template<class T> int fo(Bx<T>) { return 2; } int fi(const N &, int) { return 1; } template<class T> int fi(const T &, int) { return 2; }
int main() { N n; int i = 0; Bx<int> bi(3); Bx<double> bd = bi; const Bx<int> cb(4); Bx<double> be(cb);
  printf("%d %d\n", use(n), late(n, 'c')); printf("%d %d\n", cond(n, 'c'), cond(n, '\1')); printf("%d %d\n", el(n, 'c'), df(n, 'c')); printf("%d %d %d\n", us(3, 'c'), us(3, 4), nu(&i, 'c')); printf("%d %d\n", bo(&i, n), eu(en, n));
  printf("%.0f %.0f %d %d %d\n", bd.v, be.v, fo(bi), fo(bd), fi(n, 'c')); printf("%d %d %d\n", cl(n, 'c'), ms(3, 'c'), ms(i, 'c')); }
