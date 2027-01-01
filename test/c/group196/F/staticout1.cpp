struct S { int a; S(int x) : a(x) {} };
template <class T> struct Q { static T arr[2]; }; template <class T> T Q<T>::arr[2] = {7, 8};
int main() { return Q<S>::arr[1].a - 8; }
