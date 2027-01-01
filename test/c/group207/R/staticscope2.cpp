// ... and nothing that no scope declares.
template <class T> struct Q { static const int n = 3; static T o; static T p; };
template <class T> T Q<T>::o = n;
template <class T> T Q<T>::p = zz;
int main() { return 0; }
