#include <sstream>
#include <cstdio>
void g(std::istream &); int main() { std::stringstream s; s << 31; g(s); } void g(std::istream &i) { int k; i >> k; std::printf("%d\n", k); }
