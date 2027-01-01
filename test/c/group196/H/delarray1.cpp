// delete[] over a class with a destructor that frees its own field (1.6.214)
#include <cstdio>
#include <cstdlib>
struct Row { own int *v; int k; Row() : v(nullptr), k(0) {} ~Row() { std::free(v); } };
struct Rows { own Row *d; int n; Rows() : d(new Row[2]), n(2) {} ~Rows() { delete[] d; } };
int main() { Rows q; std::printf("%d\n", q.d[1].k); return 0; }
