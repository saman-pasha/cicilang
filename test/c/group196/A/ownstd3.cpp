// the program's plain struct of a library class template's name, given a braced list (1.6.218)
#include <vector>
#include <cstdio>
struct vector { float x, y; }; vector operator+(vector a, vector b) { return {a.x + b.x, a.y + b.y}; }
vector gv{7, 8}; template <class T> struct box { T t; };
int main() { vector v{1, 2}; std::vector<int> w{1, 2, 3}; std::vector u{4, 5}; v = v + vector{3, 4}; box<vector> b{v}; std::printf("%g %d %d %g %g\n", v.x, (int)w.size(), (int)u.size(), gv.y, b.t.y); }
