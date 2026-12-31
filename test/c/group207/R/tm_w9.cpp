extern "C" int printf(const char *, ...);
template <class T1> concept A1 = A1<int>;
template <class T1> concept B1 = requires(T1 t1) { requires B1<T1*>; };
template <class T1> concept C1 = sizeof(T1) == 1 || C1<T1>;
namespace n1 { template <class T1> concept D1 = n1::D1<T1>; }
int go1() { return A1<int> + B1<int> + C1<char>; }
int main() { return 0; }
