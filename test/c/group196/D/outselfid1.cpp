#include <cstdio>
template <class T> struct Out {
  template <class U> struct In { T t; U u; T sum() const { return t + T(u); } };
  typename Out<T>::template In<char> two;
  Out<T>::In<short> three[2];
  typename Out<T>::template In<T> *p;
  int size() const { return int(sizeof two + sizeof three); }
};
template <class K, class V> struct Table {
  template <bool Const> struct Iter { typename Table<K, V>::template Iter<!Const> *other; int at; };
  typename Table<K, V>::template Iter<false> first{nullptr, 3};
  typename Table<K, V>::template Iter<true> last{&first, 9};
  int span() const { return last.at - last.other->at; }
};
int main() {
  Out<long> o{{40, 2}, {{1, 2}, {3, 4}}, nullptr};
  Out<long>::In<long> q{5, 6};
  o.p = &q;
  printf("%ld %ld %ld %ld %d\n", o.two.sum(), o.three[0].sum(), o.three[1].sum(), o.p->sum(), o.size());
  Table<int, char> t;
  printf("%d\n", t.span());
  return 0;
}
