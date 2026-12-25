// refused: a template's push of what a const reference names, over an element that owns (1.6.218): the memory would be freed by both, `clone(x)' copies it
#include <vector.pl>
#include <string.pl>
template <class T> struct box { vector<T> v; void put(const T &x) { push(v, x); } int n() const { return (int)len(v); } };
int main() { box<string> s; s.put(string("a text that is on the heap, past fifteen")); return s.n(); }
