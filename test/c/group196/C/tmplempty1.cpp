// 1.6.214: an empty body's word is the template's, never an instance's
template <int N> int rle(int k) { int i; for (i = 0; i < N; ++i); return i + k; }
int main() { return rle<10>(1) + rle<8>(2) - 21; }
