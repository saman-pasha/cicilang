struct C5 { operator bool() const { return true; } }; int f0(long long); int f0(int &&); int f2(long); int f2(int);
int main() { C5 c5; f0(c5);
 f2(c5); }
