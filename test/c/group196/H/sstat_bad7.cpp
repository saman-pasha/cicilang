/* an inline function's static object that has a drop: each unit would drop it */
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include "../../run/autodrop.pl"
inline int count() { static track<int> t; if (!t.tag) t = tracked<int>("s", 1); return ++t.val; }
int main() { std::printf("%d\n", count()); return 0; }
