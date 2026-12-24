#include <vector.pl>
#include <string.pl>
template <class T> struct box { vector<T> v; int n() const { return (int)len(v); } T last() const { return v[len(v) - 1]; } };
template struct box<string>;
int main() { box<string> b; return b.n(); }
