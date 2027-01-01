// ... and a name that a macro gives
#include <iostream>
#include <string>
#define string std::string
#define OUT std::cout
struct cout_t { int cout; } c{1}; struct E : cout_t { int f() { return cout << 1; } };
int main() { string s = "ab"; OUT << s << std::endl; E e; e.cout = 2; return e.f() - 4; }
