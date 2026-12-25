#include <cstring>
int b[strlen("abc")];
int main() { int c[strlen("abcd")]; static int d[strlen("ab")]; return sizeof b / 4 - 3 + sizeof c / 4 - 4; }
struct S { int e[strlen("a")]; int f : strlen("abc"); };
