int old() __attribute__((unavailable("no"))); int older(int) __attribute__((deprecated)); int hid() __attribute__((deprecated("h")));
struct T { int (*a)(); int (*b)(int); };
T t = { old, older };
int (*tab[])() = { hid, &hid };
int vals[] = { hid(), 2, hid() };
struct C { int m() __attribute__((deprecated("m"))); static int s() __attribute__((deprecated("s"))); };
int (C::*pm)() = &C::m;
int (*ps)() = &C::s;
int main() { return tab[0] == 0; }
