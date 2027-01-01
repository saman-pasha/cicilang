// ... and a braced temporary, a static member and a scalar made by its type (1.6.219)
struct St { int a, b; const int *q = nullptr; }; struct Q { int v; constexpr Q(int i, int = 0) : v(i) {} constexpr bool operator==(const Q &o) const { return v == o.v; } }; template <class T> struct B { T t; }; namespace n { struct K { int k; }; }
static_assert(St{}.q != nullptr);
static_assert(St{1, 2}.a == 2);
static_assert(Q{4}.v == 5);
static_assert(Q(4).v == 5);
static_assert(Q(4, 1).v == 5);
static_assert(Q{4, 1}.v == 5);
static_assert(B<int>{3}.t == 5);
static_assert(n::K{3}.k == 5);
static_assert(Q{4} == Q{5});
static_assert(int{3} == 4);
static_assert(int(3) == 4);
static_assert(int() == 4);
static_assert(char{'a'} == 4);
struct Sv { static constexpr const int *p = nullptr; static constexpr int z = 4; static constexpr double d = 1.5; static constexpr char c = 'c'; static constexpr bool b = true; const int *q = nullptr; };
static_assert(Sv::p != nullptr);
static_assert(Sv::z == 5);
static_assert(Sv::d == 2.5);
static_assert(Sv::c == 'd');
static_assert(Sv::b != Sv::b);
static_assert(Sv{}.q != nullptr);
static_assert(sizeof(int) == 8ull);
static_assert(5ll == sizeof(long));
