/* an inline function's static object that has a drop: one in the program, dropped once (1.6.214) */
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include "../../run/autodrop.pl"
inline int count() { static track<int> t; if (!t.tag) t = tracked<int>("s", 1); return ++t.val; }
int main() { std::printf("%d\n", count()); return 0; }
