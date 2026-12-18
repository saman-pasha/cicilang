struct S { template <class T> T m(T x) { return x; } int plain(int x) { return x; } };
template int S::plain(int);
int main() { return 0; }
