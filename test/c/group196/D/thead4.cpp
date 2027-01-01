template <class T, class U = int> int f(T, U);
template <class A, class B = int> int f(A, B) { return 1; }
template <class T, int N = 3> int g(T (&)[N]);
template <class A, int M = 4> int g(A (&)[M]);
template <class T, T N = 3> int h(T);
template <class A, A M = 4> int h(A);
template <class T, long N = 3> int h(T);
template <class T = int, class... R> int k(R...);
template <class A = int, class... Q> int k(Q...);
int main() { return 0; }
