extern "C" int printf(const char *, ...);
template<class X> struct Sp { template<class T> struct Q { static int v() { return 0; } int k; }; };
template<> template<> struct Sp<char>::Q<int> { static int v() { return 5; } int j[4]; }; template<class X> template<class T> struct Sp<X>::Q<T *> { static int v() { return 6; } };
int main() { printf("%d %d %d\n", Sp<char>::Q<int>::v(), Sp<int>::Q<char>::v(), (int)sizeof(Sp<char>::Q<int>)); printf("%d %d\n", Sp<char>::Q<int *>::v(), Sp<int>::Q<int>::v()); }
