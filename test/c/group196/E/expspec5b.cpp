template <class T> struct N { static int id() { return 1; } int m() { return 2; } static int n; };
template <class T> int N<T>::n = 3;
template <> int N<int>::id() { return 11; }
template <> int N<int>::m() { return 22; }
template <> int N<int>::n = 33;
