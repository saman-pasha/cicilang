template <class E> struct List { E v; };
template <class T> struct Box { typedef T value_type; int f(List<char> l) const { return 20; } int f(List<value_type> l) const { return 10; } int g(const List<value_type> &l, int) { return 1; } int g(const List<value_type> &l, long) { return 2; } int h(value_type, int) { return 1; } int h(value_type, char) { return 2; } };
int main() { Box<int> b; List<int> li; List<char> lc; return b.f(li) + b.f(lc) + b.g(li, 1) + b.h(1, 'c'); }
