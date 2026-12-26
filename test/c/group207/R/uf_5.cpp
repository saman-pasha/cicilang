#include <vector>
#include <string>
struct V : std::vector<int> { using std::vector<int>::vector; using std::vector<int>::size; using std::vector<int>::iterator; using vector::push_back; }; struct W : std::string { using std::string::string; using std::string::size; using basic_string::npos; };
template <class T> struct L : std::vector<T> { using B = std::vector<T>; using B::B; using B::size; using typename B::iterator; using std::vector<T>::begin; }; int main() { V v; L<int> l; return v.size() + l.size(); }
