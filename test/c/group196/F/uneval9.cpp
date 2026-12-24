#include <typeinfo>
int gi; const char *gn = typeid(gi++).name();
const char *g(int i) { auto l = [&] { return typeid(++i).name(); }; return l(); }
