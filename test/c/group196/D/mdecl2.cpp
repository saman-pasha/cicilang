extern "C" int printf(const char *, ...);
struct Rg { int b, e; int beg() const { return b; } };
template <class R> struct M1 { R r; struct It { decltype(static_cast<const R &>(r).beg()) i; int operator*() const { return i; } }; It begin() const { return {r.beg()}; } };
template <class R> struct M2 { R r; struct It { decltype(r.beg()) i; auto operator*() const { return i; } }; It begin() const { return {r.beg()}; } };
struct M4 { Rg r; struct It { decltype(r.beg()) i; auto operator*() const { return i; } }; It begin() const { return {r.beg()}; } };
template <class R> struct M5 { R r; decltype(r.beg()) i; auto get() const { return i; } };
template <class R> struct M6 { R r; struct It { using T = decltype(R().beg()); T i; auto operator*() const { return i; } }; It begin() const { return {r.beg()}; } };
struct M7 { static int st() { return 4; } decltype(st()) k = 2; auto get() const { return k + st(); } };
int main() { M1<Rg> a{{3, 4}}; M2<Rg> b{{5, 4}}; M4 d{{6, 4}}; M5<Rg> e{{3, 4}, 7}; M6<Rg> f{{8, 4}}; printf("%d %d %d %d %d %d\n", *a.begin(), *b.begin(), *d.begin(), e.get(), *f.begin(), M7().get()); }
