void a6(int &&); void a6(float); void a7(long &&); void a7(int); void a8(long &&); void a8(double &&); void a9(const long &); void a9(long &&); void b1(int &&, int); void b1(const int &, long); void b2(short &&, int); void b2(int, long); enum E { e1 }; void b3(int &&); void b3(long);
int main() { long long ll = 1; int i = 0; a6(ll); a6(1);
 a7(1); a7(1L); a7(ll);
 a8(1); a8(1L); a9(1); a9(ll);
 b1(1, 2); b1(i, 1);
 b2(1, 1); b2(1, 1L); b3(e1); b3('c'); }
