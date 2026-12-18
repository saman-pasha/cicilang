// the objects of static storage that are constants and those that are not, as clang++'s IR words them (1.6.172): a const scalar,
// an array, a plain record, a class with a base and a constexpr class are constants; one with a mutable member, a destructor
// or an initializer that the run time makes is none
int f() { return 6; }
struct Pt { int x, y; };
struct Mu { int m; mutable int mu; };
struct Dt { int v; ~Dt() {} };
struct Holds { Pt p; Mu m; };
struct Der : Pt { int z; };
struct Cx { int v; constexpr Cx(int a) : v(a) {} };
extern const int k = 3;
extern const int dyn = f();
extern const int arr[3] = {1, 2, 3};
extern const int mix[2] = {1, f()};
extern const double cd = 1.5;
extern const Pt pt = {1, 2};
extern const Mu mu = {1, 2};
extern const Dt dt = {3};
extern const Holds ho = {{1, 2}, {3, 4}};
extern const Der de = {{5, 6}, 7};
extern const Pt pts[2] = {{1, 2}, {3, 4}};
extern constexpr Cx cx(9);
extern const Pt dynp = {f(), 2};
extern const char *const names[] = {"a", "b"};
const char *loose[] = {"c"};
int plain = 4;
extern thread_local const int tl2 = 9;
thread_local int tl3 = 5;
extern thread_local const Pt tlp = {1, 2};
int use() {
  static const int sl = 11; static const int sd = f(); static const Pt sp = {8, 9}; static const int sa[2] = {1, 2}; static int sm = 2; static thread_local const int tsa[2] = {3, 4}; thread_local int tsm = 1;
  return sl + sd + sp.y + sa[1] + sm + tl2 + tl3 + tlp.y + tsa[1] + tsm;
}
