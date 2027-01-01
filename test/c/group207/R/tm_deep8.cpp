template <class T> struct W { static const int v = W<W<T>>::v; };
int main() { return W<int>::v; }
