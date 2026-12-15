// a typedef of a function type with a method's qualifiers, the abominable function type ([dcl.fct]/6), is taken; a free
// prototype's are refused since 1.6.150, a typedef's are not
#include <cstdio>
typedef int F() const;
typedef int G() &&;
int main() { std::printf("%d\n", 42); return 0; }
