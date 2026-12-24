#include <string.pl>
#include <variant.pl>
int main(void) { long l = 3; variant<int, string> v = l; return (int)index(v); }
