template <class T> struct tw { T a; };
void tw() {}
template <class T> struct tx;
typedef int tx;
struct ty { int a; };
template <class T> T ty(T x);
template <class T> T tz = T(1);
int tz;
