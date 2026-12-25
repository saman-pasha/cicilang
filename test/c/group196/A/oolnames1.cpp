// (1.6.218) the members of a class template defined out of it, over names that the class declares: the header's class, the file's members
#include "oolnames1.h"
namespace Z {
  template <typename T> int A<T>::f(int c) const { int k = n + c; word_t a[k]; return sizeof a; }
  template <typename T> int A<T>::g() { word_t b = 1; return b; }
  template class A<unsigned char>;
}
int main() { Z::A<unsigned char> a{2}; return a.f(1) + a.g(); }
