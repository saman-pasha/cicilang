// std::stoi and its kin over a char text, each beside an overload for a wide string (1.6.218): the call was ambiguous
#include <cstdio>
#include <string>
int main() { int a = std::stoi("12"); long b = std::stol("34"); double c = std::stod("2.5"); int w = std::stoi(L"56"); std::printf("%d %ld %g %d\n", a, b, c, w); }
