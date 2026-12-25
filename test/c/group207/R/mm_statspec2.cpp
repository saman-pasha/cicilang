template <class T> struct W { static const int k = 2; static constexpr int n = 1; static int m; static inline int z = 3; };
template <> constexpr int W<char>::k = 12;
template <class T> int W<T>::m = 5;
template <> int W<char>::m = 6;
template <> int W<char>::z = 8;
template <> inline int W<short>::z = 9;
template <> const int W<long>::n = 9;
template <class T> constexpr int W<T>::n;
int main() { return W<int>::k + W<char>::k + W<char>::z; }
