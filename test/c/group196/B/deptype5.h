struct [[deprecated("old")]] HA { int a; };
enum HE { he1 [[deprecated]], he2 };
namespace hn { typedef int HT __attribute__((deprecated)); }
inline int hu(HA x) { return x.a + he1; }
