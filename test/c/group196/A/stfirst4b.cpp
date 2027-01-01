// (1.6.218) a function that an earlier declaration makes static, defined with no static
#include "stfirst4.h"
static int help(int);
namespace n { static int g(); }
int fa() { return help(1) + n::g() + w(1); }
int help(int a) { return a + 1; }
int n::g() { return 1; }
int w(int a) { return a; }
