#include "keyd0.h"
#include <typeinfo>
extern "C" int printf(const char *, ...);
int main() { K *k = new K; int r = k->f(); r += typeid(*k) == typeid(K); delete k; L l; printf("%d %d\n", r, other() + l.y); K m; printf("%d\n", third(&m)); }
