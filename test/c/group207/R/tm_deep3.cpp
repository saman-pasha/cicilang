template <int N> struct L { L<N + 1> m; };
int h() { return nope0; }
L<0> x;
int g() { return nope; }
int main() { }
