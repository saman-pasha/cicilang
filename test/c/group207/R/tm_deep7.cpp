template <class T> struct V { int k() { return V<V<T>>().k(); } };
int main() { return V<int>().k(); }
