// a class of the program over the library's std::istream, whose constructor names its parameter by its own two typedefs
#include <cstdio>
#include <istream>
struct Buf : std::streambuf { char b[8] = "42 7"; Buf() { setg(b, b, b + 4); } };
struct In : std::istream { int n = 1; explicit In(std::streambuf *sb) : std::istream(sb) {} };
int main() { Buf b; In in(&b); int x = 0, y = 0; in >> x >> y; std::printf("%d %d %d %d\n", x, y, in.n, (bool)in); return 0; }
