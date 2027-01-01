template <class T> struct Inc { typename T::type x; };
Inc<long> v;
int main() { return 0; }
