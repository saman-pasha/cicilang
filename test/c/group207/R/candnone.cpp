// AN ERROR WHOSE CANDIDATES THE COMPILER DOES NOT TELL YET (1.6.207): the error stands without its notes; clang++ adds the three
// constructors' and `candidate template ignored: could not match 'T[N]' against 'int''. It was `not lowered yet: statement'
struct U5 { template <class T, int N> U5(T (&)[N], int); int v; };
int main() {
  U5 u(1, 2);
  return 0;
}
