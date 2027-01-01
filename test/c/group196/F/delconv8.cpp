struct N { N(double) = delete; N(int, int) {} N(char *) {} };
struct T { template <class X> T(X) = delete; T(int, int) {} };
N arr[2] = {1.5, N(1, 2)};
int q = nosuch;
