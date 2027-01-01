// A STATIC DATA MEMBER WITH NO INITIALIZER IN ITS CLASS whose definition stands on the class's line.
extern "C" int printf(const char *, ...);
template <class T> struct R { static T k[]; static int n() { return (int)(sizeof(k) / sizeof(T)); } }; template <class T> T R<T>::k[] = {1, 2, 3, 4};
int main() { printf("%d\n", R<int>::n()); return 0; }
