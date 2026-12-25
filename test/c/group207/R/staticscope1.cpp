// A STATIC DATA MEMBER'S DEFINITION OUT OF A CLASS TEMPLATE names the class's own ([basic.scope.class]/1), and a base's.
struct B { static const int bn = 5; }; template <class T> struct Q : B { static const int n = 3; static T o, p; enum { E = 7 }; struct In { static T i; }; static int f() { return 1; } static T a[2]; };
template <class T> T Q<T>::o = n + E; template <class T> T Q<T>::p = bn; template <class T> T Q<T>::a[2] = {f(), n};
namespace n1 { template <class T> struct Z { static const int zn = 4; static T o; }; template <class T> T Z<T>::o = zn; }
int main() { return Q<int>::o + Q<long>::p + Q<int>::a[1] + n1::Z<int>::o; }
