#include <vector.pl>
template <class T> T first(vector<T> &v) { return v[0]; }
int main() { int x = 3; return first(x); }
