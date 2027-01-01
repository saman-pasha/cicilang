// 1.6.214: a member, an operator, a call and a conversion under a comma's left operand and a cast to void, asked where a candidate's type is deduced
extern "C" int printf(const char *, ...); template <class T> T &&dv(); struct Sz { int size(); int k; using type = int; }; struct No {};
template <class T> auto h1(int) -> decltype(static_cast<T *>(nullptr)->size(), 1) { return 1; } template <class T> int h1(...) { return 0; }
template <class T> auto h2(int) -> decltype(dv<T>().size(), 1) { return 1; } template <class T> int h2(...) { return 0; }
template <class T> auto h3(int) -> decltype(dv<T>().size()) { return 1; } template <class T> int h3(...) { return 0; }
template <class T> auto h4(int) -> decltype(((T *)0)->k, 1) { return 1; } template <class T> int h4(...) { return 0; }
template <class T> auto h5(int) -> decltype(static_cast<T *>(nullptr)->k) { return 1; } template <class T> int h5(...) { return 0; }
template <class T> auto h6(int) -> decltype(static_cast<T *>(0)->size()) { return 1; } template <class T> int h6(...) { return 0; }
template <class T> auto h7(T *p) -> decltype(p->size(), 1) { return 1; } int h7(...) { return 0; }
template <class T> auto h8(T *p) -> decltype(p->size()) { return 1; } int h8(...) { return 0; } template <class T> auto h9(T *p) -> decltype(void(p->k), 5) { return 1; } int h9(...) { return 0; }
template <class T, class = decltype(static_cast<T *>(nullptr)->size())> int i1(int) { return 1; } template <class T> int i1(...) { return 0; } template <class T, class = decltype(dv<T>().k, 0)> int i2(int) { return 1; } template <class T> int i2(...) { return 0; } template <class T, int = sizeof(static_cast<T *>(nullptr)->k)> int i3(int) { return 1; } template <class T> int i3(...) { return 0; }
int main() { printf("%d%d %d%d %d%d %d%d %d%d %d%d\n", h1<Sz>(0), h1<No>(0), h2<Sz>(0), h2<No>(0), h3<Sz>(0), h3<No>(0), h4<Sz>(0), h4<No>(0), h5<Sz>(0), h5<No>(0), h6<Sz>(0), h6<No>(0)); Sz s; No n; printf("%d%d %d%d %d%d\n", h7(&s), h7(&n), h8(&s), h8(&n), h9(&s), h9(&n)); printf("%d%d %d%d %d%d\n", i1<Sz>(0), i1<No>(0), i2<Sz>(0), i2<No>(0), i3<Sz>(0), i3<No>(0)); }
