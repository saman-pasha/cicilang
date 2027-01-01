#include <cstdio>
#include <cstdlib>
#include <vector.pl>
template <class T> size_t q(const T &x) { return 1; }
template <> size_t q<vector<int> >(const vector<int> &x) { return 100 + len(x); }
int main() { vector<int> v = [1, 2]; vector<double> d; printf("%zu %zu %zu\n", q(v), q(d), q(3)); return 0; }
