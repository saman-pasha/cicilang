// a `using enum' in a block, no using-directive in the program
#include <cstdio>
enum class Col { red, green };
template <class T> int b8(T t) { using enum Col; return t == red ? 1 : 2; }
int main() { printf("%d\n", b8(Col::green)); }
