// a note at the declaration of an object whose address stands above it (1.6.214)
int v = 3;
constexpr const int *a9 = &v;
enum { e1 = v };
template <int N> struct T {}; T<v> tt;
void s(int x) { switch (x) { case v: break; } }
