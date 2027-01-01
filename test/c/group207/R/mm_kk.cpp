template <class T> T tp(T x) { return x; }
int tp;
template <class T> T tq(T x) { return x; }
struct tq { int a; };
template <class T> T tr(T x);
typedef int tr;
int ts;
template <class T> T ts(T x);
template <class T> struct tu { T a; };
int tu;
template <class T> struct tv { T a; };
int tv() { return 1; }
