template <class T> extern T ta;
template <class T> T ta = T(1);
template <class T> constexpr int tb = 1;
template <> constexpr int tb<int> = 2;
template <class T> constexpr int tb<T *> = 3;
int main() { return tb<int> - 2 + tb<char *> - 3 + tb<char> - 1; }
