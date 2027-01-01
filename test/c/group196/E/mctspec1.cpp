extern "C" int printf(const char *, ...);
struct Sp { template<class T> static int w(T) { return 1; } template<class T> struct Q { static int v() { return 0; } int k = 1; }; template<class T> struct R; };
template<> struct Sp::Q<int> { static int v() { return 5; } int j = 2, l = 3; }; template<class T> struct Sp::Q<T *> { static int v() { return 6; } }; template<class T> struct Sp::R { T t; }; template<> struct Sp::R<char> { int big[4]; };
namespace n { struct O { template<class T> struct Q { static int v() { return 0; } }; }; template<> struct O::Q<int> { static int v() { return 7; } }; } template<> struct n::O::Q<char> { static int v() { return 8; } };
int main() { printf("%d %d %d %d\n", Sp::Q<int>::v(), Sp::Q<char>::v(), Sp::Q<char *>::v(), (int)sizeof(Sp::Q<int>)); printf("%d %d\n", (int)sizeof(Sp::R<char>), (int)sizeof(Sp::R<short>)); printf("%d %d %d\n", n::O::Q<int>::v(), n::O::Q<char>::v(), n::O::Q<long>::v()); }
