// (1.6.218) a function that an earlier declaration makes static, defined with no static
#include "stfirst4.h"
static int help(int);
namespace n { static int g(); }
int fa();
int main() { return help(1) + fa() + n::g() + w(1) - 10; }
int help(int a) { return a; }
int n::g() { return 3; }
int w(int a) { return a; }
