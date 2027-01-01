template <class T> struct W {
  static const int k = 2;
  static constexpr int n = 1;
  static const int j;
};
template <> const int W<char>::k = 12;
template <class T> const int W<T>::k = 5;
template <class T> const int W<T>::j = 5;
int main() { return W<int>::k + W<short>::j; }
